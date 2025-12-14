// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Keep3rJob} from 'contracts/Keep3rJob.sol';
import {ISwapper, Swapper} from 'contracts/Swapper.sol';
import {Test} from 'forge-std/Test.sol';
import {IERC20} from 'forge-std/interfaces/IERC20.sol';
import {IKeep3r} from 'interfaces/IKeep3r.sol';

contract IntegrationBase is Test {
  uint256 internal constant _FORK_BLOCK = 18_920_905;

  address internal _governor = 0x95d8929Afe5e2C79C82E6eb144Ad3a6647E1d763;
  address internal _router = 0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D;
  address internal _keeper = 0x9429cd74A3984396f3117d51cde46ea8e0e21487;

  IERC20 internal _weth = IERC20(0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2);
  IERC20 internal _dai = IERC20(0x6B175474E89094C44Da98b954EedeAC495271d0F);
  IKeep3r internal _keep3r = IKeep3r(0xeb02addCfD8B773A5FFA6B9d1FE99c566f8c44CC);

  Swapper internal _swapper;
  Keep3rJob internal _job;

  function setUp() public {
    vm.createSelectFork(vm.rpcUrl('mainnet'), _FORK_BLOCK);

    assertGt(address(_router).code.length, 0);
    assertGt(address(_weth).code.length, 0);
    assertGt(address(_dai).code.length, 0);
    assertGt(address(_keep3r).code.length, 0);

    vm.prank(_governor);
    _swapper = new Swapper(address(_weth), address(_dai), _router, _governor);
    _job = new Keep3rJob(address(_swapper), address(_keep3r));
  }
}
