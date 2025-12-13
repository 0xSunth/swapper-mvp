// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from 'forge-std/Test.sol';
import {Swapper, ISwapper} from 'contracts/Swapper.sol';
import {IERC20} from 'forge-std/interfaces/IERC20.sol';

contract IntegrationBase is Test {
  uint256 internal constant _FORK_BLOCK = 18_920_905;

//   address internal _governor = 0x95d8929afe5e2c79c82e6eb144ad3a6647e1d763;
//   address internal _router = 0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D;

//   IERC20 internal _weth = IERC20(0xc02aaa39b223fe8d0a0e5c4f27ead9083c756cc2);
//   IERC20 internal _dai = IERC20(0x6B175474E89094C44Da98b954EedeAC495271d0F);

//   Swapper internal _swapper;

//   function setUp() public {
//     vm.createSelectFork(vm.rpcUrl('mainnet'), _FORK_BLOCK);
//     vm.prank(_governor);
//     _swapper = new Swapper(address(_weth), address(_dai), _router, _governor);
//   }

}
