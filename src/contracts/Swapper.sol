// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {ISwapper} from 'interfaces/ISwapper.sol';
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract Swapper is ISwapper, ReentrancyGuard, Ownable {
  using SafeERC20 for IERC20;

  IERC20 public immutable FROM_TOKEN;
  IERC20 public immutable TO_TOKEN;

  uint256 public totalDeposits;

  mapping(address => uint256) public deposits;

  /**
   * @notice Initialize both from and to tokens
   * @param _fromToken Initial fromToken
   * @param _toToken Initial toToken
   * @param _governor Initial governor
   */
  constructor(address _fromToken, address _toToken, address _governor) Ownable(_governor) {
    if (_fromToken == address(0) || _toToken == address(0) || _governor == address(0)) revert Swapper_ZeroAddress();

    FROM_TOKEN = IERC20(_fromToken);
    TO_TOKEN = IERC20(_toToken);
  }

  function provide(uint256 amount) external nonReentrant {
    if (amount == 0) revert Swapper_ZeroAmount();

    IERC20 _fromToken = FROM_TOKEN;

    totalDeposits += amount;
    deposits[msg.sender] += amount;

    _fromToken.safeTransferFrom(msg.sender, address(this), amount);
    // uniswap intégration

    emit Provided(msg.sender, amount);
  }

  function swap() external nonReentrant {
    if (totalDeposits == 0 && address(this).balance == 0) revert Swapper_NoSwapAvailable();
    if (TO_TOKEN.balanceOf(address(this)) == 0) revert Swapper_NoLiquidityProvided();

    uint256 _totalDeposits = totalDeposits;

    totalDeposits -= _totalDeposits;

    // emit Swapped(msg.sender, );
  }

  function withdraw() external {
    if (deposits[msg.sender] == 0) revert Swapper_NoTokensProvided();

    IERC20 _fromToken = FROM_TOKEN;
    uint256 _deposits = deposits[msg.sender];

    totalDeposits -= _deposits;
    deposits[msg.sender] -= _deposits;

    _fromToken.safeTransfer(msg.sender, _deposits);

    emit Withdrawn(msg.sender, _deposits);
  }
}
