// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Vm} from 'forge-std/Test.sol';
import {IntegrationBase} from 'test/integration/IntegrationBase.sol';

contract IntegrationSwapper is IntegrationBase {
  function test_Swap() public {
    vm.recordLogs();

    deal(address(_swapper), 1 ether);
    deal(address(_weth), address(_swapper), 1e18);

    uint256 _beforeETH = address(_swapper).balance;
    uint256 _beforeWETH = _weth.balanceOf(address(_swapper));
    uint256 _beforeDAI = _dai.balanceOf(address(_swapper));

    assertEq(_beforeETH, 1 ether);
    assertEq(_beforeWETH, 1e18);
    assertEq(_beforeDAI, 0);

    _swapper.swap();

    (uint256 _amountIn, uint256 _amountOut) = _findSwappedEvent();

    assertEq(address(_swapper).balance, 0);
    assertEq(_weth.balanceOf(address(_swapper)), 0);
    assertEq(_dai.balanceOf(address(_swapper)), _amountOut);
  }

  function _findSwappedEvent() internal returns (uint256 amountIn, uint256 amountOut) {
    bytes32 _sig = keccak256('Swapped(address,uint256,uint256)');
    Vm.Log[] memory entries = vm.getRecordedLogs();
    for (uint256 i; i < entries.length; i++) {
      if (entries[i].emitter == address(_swapper) && entries[i].topics[0] == _sig) {
        (amountIn, amountOut) = abi.decode(entries[i].data, (uint256, uint256));
        return (amountIn, amountOut);
      }
    }
    revert('Event not found');
  }
}
