// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.30;

import {MockERC20} from '../mocks/MockERC20.sol';
import {ISwapper, Swapper} from 'contracts/Swapper.sol';
import {Test} from 'forge-std/Test.sol';

contract UnitSwapper is Test {
  address internal _governor = makeAddr('governor');
  address internal _router = makeAddr('router');
  address internal _job = makeAddr('job');

  MockERC20 internal _weth;
  MockERC20 internal _dai;
  Swapper internal _swapper;

  function setUp() external {
    _weth = new MockERC20('WETH', 'WETH');
    _dai = new MockERC20('Dai', 'DAI');

    vm.prank(_governor);
    _swapper = new Swapper(address(_weth), address(_dai), _router, _governor);
  }

  function test_ConstructorWithZeroAddress() public {
    vm.expectRevert(ISwapper.Swapper_ZeroAddress.selector);
    _swapper = new Swapper(address(0), address(_dai), _router, _governor);
    vm.expectRevert(ISwapper.Swapper_ZeroAddress.selector);
    _swapper = new Swapper(address(_weth), address(0), _router, _governor);
    vm.expectRevert(ISwapper.Swapper_ZeroAddress.selector);
    _swapper = new Swapper(address(_weth), address(_dai), address(0), _governor);
  }

  function test_Provide_WhenPassingValidAmount() public {
    uint256 _amount = 10e18;
    _provideWethToken(_governor, _amount);

    assertEq(_swapper.wethProvided(_governor), _amount);
    assertEq(_weth.balanceOf(address(_swapper)), _amount);
  }

  function test_Provide_WhenEthTokensReceived() public {
    uint256 _amount = 0.1 ether;
    uint256 _beforeEthBalance = address(_swapper).balance;

    vm.deal(_governor, _amount);
    vm.prank(_governor);
    (bool ok,) = address(_swapper).call{value: _amount}('');

    assertEq(_swapper.ethProvided(_governor), _amount);
    assertEq(address(_swapper).balance, _beforeEthBalance + _amount);
  }

  function test_Withdraw_WhenWethTokensProvided() public {
    uint256 amount = 10e18;
    _provideWethToken(_governor, amount);

    uint256 _beforeWethBalance = _weth.balanceOf(address(_swapper));
    uint256 _beforeWethProvided = _swapper.wethProvided(_governor);

    vm.prank(address(_governor));
    _swapper.withdraw();

    assertEq(_weth.balanceOf(address(_swapper)), _beforeWethBalance - _beforeWethProvided);
    assertEq(_swapper.wethProvided(_governor), 0);
  }

  function test_Withdraw_WhenEthTokensProvided() public {
    uint256 _amount = 10e18;
    uint256 _beforeEthBalance = address(_swapper).balance;
    uint256 _beforeEthProvided = _swapper.ethProvided(_governor);

    vm.deal(_governor, _amount);
    vm.prank(_governor);
    (bool ok,) = address(_swapper).call{value: _amount}('');

    vm.prank(address(_governor));
    _swapper.withdraw();

    assertEq(_weth.balanceOf(address(_swapper)), _beforeEthBalance - _beforeEthProvided);
    assertEq(_swapper.ethProvided(_governor), 0);
  }

  function _provideWethToken(address _account, uint256 _amount) internal {
    _weth.mint(_account, _amount);

    vm.startPrank(_account);
    _weth.approve(address(_swapper), _amount);
    _swapper.provide(_amount);
    vm.stopPrank();
  }
}

