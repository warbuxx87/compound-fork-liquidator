// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.6.10;

import "../uniswap/SafeMath.sol";
import "./IFlashLoanRecipient.sol";
import "./IBalancerVault.sol";
import "hardhat/console.sol";

contract BalancerFlashLoan is IFlashLoanRecipient {
    using SafeMath for uint256;

    address public immutable vault;

    constructor(address _vault) public{
        vault = _vault;
    }

    function receiveFlashLoan(
        IERC20[] memory tokens,
        uint256[] memory amounts,
        uint256[] memory feeAmounts,
        bytes memory
    ) external override {
    
            IERC20 token = tokens[0];
            uint256 amount = amounts[0];
            console.log("borrowed amount:", amount);
            uint256 feeAmount = feeAmounts[0];
            console.log("flashloan fee: ", feeAmount);

            // Return loan
            token.transfer(vault, amount);
    }

    function flashLoan(
        IERC20[] memory tokens,
        uint256[] memory amounts,
        bytes memory userData
    ) external {
        IBalancerVault(vault).flashLoan(
            IFlashLoanRecipient(address(this)),
            tokens,
            amounts,
            userData
        );
    }
}