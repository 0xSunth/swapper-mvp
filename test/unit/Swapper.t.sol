// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.30;

import {Test} from 'forge-std/Test.sol';
import {Swapper, ISwapper} from 'contracts/Swapper.sol';
import {MockERC20} from "../mocks/MockERC20.sol";

contract UnitSwapper is Test {
  address internal _governor = makeAddr('governor');

  MockERC20 internal _fromToken;
  MockERC20 internal _toToken;
  Swapper internal _swapper;

  function setUp() external {
    _fromToken = new MockERC20("From", "FROM");
    _toToken = new MockERC20("To", "TO");

    vm.prank(_governor);
    _swapper = new Swapper(address(_fromToken), address(_toToken), _governor);
  }

  function test_ConstructorWithZeroAddress() public {
    vm.expectRevert(ISwapper.Swapper_ZeroAddress.selector);
    _swapper = new Swapper(address(0), address(_toToken), _governor);
    vm.expectRevert(ISwapper.Swapper_ZeroAddress.selector);
    _swapper = new Swapper(address(_fromToken), address(0), _governor);
  }

  function test_Provide_WhenPassingValidAmount() public {
    uint256 amount = 10e18;
    _provideFromToken(_governor, amount);

    assertEq(_swapper.totalDeposits(), amount);
    assertEq(_swapper.deposits(_governor), amount);
  }

  function test_Swap_WhenAvailableWithLiquidityProvided() public {
    uint256 amount = 10e18;
    _provideFromToken(_governor, amount);

    vm.prank(address(_swapper));
    _toToken.mint(address(_swapper), amount);

    _swapper.swap();

    assertEq(_swapper.totalDeposits(), 0);
  }

  function test_Withdraw_WhenTokensProvided() public {
    uint256 amount = 10e18;
    _provideFromToken(_governor, amount);

    uint256 _prevTotalDeposits = _swapper.totalDeposits();
    uint256 _deposits = _swapper.deposits(_governor);

    vm.prank(address(_governor));
    _swapper.withdraw();

    assertEq(_swapper.totalDeposits(), _prevTotalDeposits - _deposits);
    assertEq(_swapper.deposits(_governor), _deposits - _deposits);
  }

  function _provideFromToken(address _account, uint256 _amount) internal {
    _fromToken.mint(_account, _amount);

    vm.startPrank(_account);
    _fromToken.approve(address(_swapper), _amount);
    _swapper.provide(_amount);
    vm.stopPrank();
  }
}
