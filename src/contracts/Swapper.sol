// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Ownable} from '@openzeppelin/contracts/access/Ownable.sol';
import {IERC20} from '@openzeppelin/contracts/token/ERC20/IERC20.sol';
import {SafeERC20} from '@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol';
import {ReentrancyGuard} from '@openzeppelin/contracts/utils/ReentrancyGuard.sol';
import {ISwapper} from 'interfaces/ISwapper.sol';
import {IWETH9} from 'interfaces/IWETH9.sol';
import {IUniswapV2Router02} from 'interfaces/uniswap/IUniswapV2Router02.sol';

contract Swapper is ISwapper, ReentrancyGuard, Ownable {
  using SafeERC20 for IERC20;

  uint256 public constant SLIPPAGE_BPS = 50;

  IERC20 public immutable WETH;
  IERC20 public immutable DAI;
  IUniswapV2Router02 public immutable ROUTER;

  address public job;

  mapping(address => uint256) public ethProvided;
  mapping(address => uint256) public wethProvided;

  modifier onlyJob() {
    if (msg.sender != job) revert Swapper_OnlyJob();
    _;
  }

  /**
   * @notice Initialize both weth and dai tokens
   * @param _weth Initial weth token address
   * @param _dai Initial dai token address
   * @param _governor Initial governor address
   */
  constructor(address _weth, address _dai, address _router, address _governor) Ownable(_governor) {
    if (_weth == address(0) || _dai == address(0) || _router == address(0) || _governor == address(0)) {
      revert Swapper_ZeroAddress();
    }

    WETH = IERC20(_weth);
    DAI = IERC20(_dai);
    ROUTER = IUniswapV2Router02(_router);
  }

  function provide(uint256 _amount) external nonReentrant {
    if (_amount == 0) revert Swapper_ZeroAmount();

    IERC20 _weth = WETH;

    wethProvided[msg.sender] += _amount;

    _weth.safeTransferFrom(msg.sender, address(this), _amount);

    emit Provided(msg.sender, _amount);
  }

  function swap() external nonReentrant {
    if (address(this).balance > 0) {
      IWETH9(ROUTER.WETH()).deposit{value: address(this).balance}();
    }

    uint256 _amountIn = IWETH9(ROUTER.WETH()).balanceOf(address(this));
    WETH.approve(address(ROUTER), _amountIn);

    address[] memory path = new address[](2);
    path[0] = address(address(WETH));
    path[1] = address(address(DAI));

    uint256[] memory _amountsOut = ROUTER.getAmountsOut(_amountIn, path);
    uint256 _expectedOut = _amountsOut[_amountsOut.length - 1];
    uint256 _amountOutMin = (_expectedOut * (10_000 - SLIPPAGE_BPS)) / 10_000;
    uint256 _deadline = block.timestamp + 20 minutes;

    uint256[] memory _amounts =
      ROUTER.swapExactTokensForTokens(_amountIn, _amountOutMin, path, address(this), _deadline);
    uint256 _amountOut = _amounts[_amounts.length - 1];

    emit Swapped(msg.sender, _amountIn, _amountOut);
  }

  function withdraw() external {
    if (ethProvided[msg.sender] == 0 && wethProvided[msg.sender] == 0) revert Swapper_NoTokensProvided();

    uint256 _ethProvided = ethProvided[msg.sender];
    uint256 _wethProvided = wethProvided[msg.sender];

    if (ethProvided[msg.sender] > 0) {
      ethProvided[msg.sender] -= _ethProvided;

      (bool success,) = address(this).call{value: _ethProvided}('');
      require(success, 'Failed to send ETH');

      emit Withdrawn(msg.sender, _ethProvided);
    } else {
      wethProvided[msg.sender] -= _wethProvided;

      IERC20 _weth = WETH;
      _weth.safeTransfer(msg.sender, _wethProvided);

      emit Withdrawn(msg.sender, _wethProvided);
    }
  }

  function setKeeperJob(address _job) external onlyOwner {
    if (_job == address(0)) revert Swapper_ZeroAddress();
    job = _job;
  }

  receive() external payable {
    if (msg.value == 0) revert Swapper_ZeroAmount();
    ethProvided[msg.sender] += msg.value;
    emit Provided(msg.sender, msg.value);
  }
}

