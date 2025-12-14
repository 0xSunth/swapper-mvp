// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

/**
 * @title Swapper Contract
 * @author 0xSunth
 * @notice
 */
interface ISwapper {
  /*///////////////////////////////////////////////////////////////
                            EVENTS
  //////////////////////////////////////////////////////////////*/

  event Provided(address indexed owner, uint256 amount);

  event Swapped(address indexed owner, uint256 amountIn, uint256 amountOut);

  event Withdrawn(address indexed owner, uint256 amount);

  /*///////////////////////////////////////////////////////////////
                            ERRORS
  //////////////////////////////////////////////////////////////*/

  error Swapper_ZeroAddress();

  error Swapper_ZeroAmount();

  error Swapper_NoSwapAvailable();

  error Swapper_NoTokensProvided();

  error Swapper_NoLiquidityProvided();

  error Swapper_OnlyJob();

  /*///////////////////////////////////////////////////////////////
                            VARIABLES
  //////////////////////////////////////////////////////////////*/

  /*///////////////////////////////////////////////////////////////
                            LOGIC
  //////////////////////////////////////////////////////////////*/

  function provide(uint256 amount) external;

  function swap() external;

  function withdraw() external;
}
