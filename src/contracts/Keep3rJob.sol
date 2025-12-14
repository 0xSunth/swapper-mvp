// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {IKeep3r} from 'interfaces/IKeep3r.sol';
import {ISwapper} from 'interfaces/ISwapper.sol';

contract Keep3rJob {
  error NotWorkable();
  error KeeperNotValid();
  error ZeroAddress();

  event JobExecuted(address indexed caller);

  uint256 public constant COOLDOWN = 10 minutes;

  ISwapper public immutable SWAPPER;
  IKeep3r public immutable KEEP3R;

  uint256 public lastWorkAt;

  modifier validateAndPayKeeper(address _keeper) {
    if (!IKeep3r(KEEP3R).isKeeper(_keeper)) revert KeeperNotValid();
    _;
    IKeep3r(KEEP3R).worked(_keeper);
  }

  constructor(address _swapper, address _keep3r) {
    if (address(_swapper) == address(0) || address(_keep3r) == address(0)) revert ZeroAddress();
    SWAPPER = ISwapper(_swapper);
    KEEP3R = IKeep3r(_keep3r);
  }

  function work() external validateAndPayKeeper(msg.sender) {
    if (!workable()) revert NotWorkable();

    SWAPPER.swap();

    emit JobExecuted(msg.sender);
  }

  function workable() internal returns (bool) {
    return block.timestamp >= lastWorkAt + COOLDOWN;
  }
}
