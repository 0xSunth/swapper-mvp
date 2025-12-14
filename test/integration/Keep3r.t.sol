// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Vm} from 'forge-std/Test.sol';
import {IntegrationBase} from 'test/integration/IntegrationBase.sol';

contract IntegrationKeeper is IntegrationBase {
  function test_Work() public {
    vm.recordLogs();

    deal(address(_governor), 1 ether);

    vm.prank(_governor);
    _swapper.setKeeperJob(address(_job));
    _keep3r.addJob(address(_job));
    (bool ok,) = address(_swapper).call{value: 0.1 ether}('');
    vm.stopPrank();

    vm.prank(_keeper);
    _job.work();
  }
}
