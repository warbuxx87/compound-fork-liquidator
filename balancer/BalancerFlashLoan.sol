// SPDX-License-Identifier: UNLICENSED

pragma solidity ^0.6.10;

import "../uniswap/SafeMath.sol";
import "../uniswap/SafeERC20.sol";
import "../uniswap/IUniswapV2Pair.sol";
import "../uniswap/IUniswapV2Factory.sol";
import "./IFlashLoanRecipient.sol";
import "./IBalancerVault.sol";
import "../uniswap/IUniswapV2Router02.sol";
import "hardhat/console.sol";

contract BalancerFlashLoan is IFlashLoanRecipient {
    using SafeMath for uint256;
    using SafeERC20 for IERC20;

    //balancer vault address
    address public vault = 0xBA12222222228d8Ba445958a75a0704d566BF2C8;

    //pointer to the sushiswapRouter
    IUniswapV2Router02 public sushiSwapRouter = IUniswapV2Router02(0xd9e1cE17f2641f24aE83637ab66a2cca9C378B9F);
    address[] path = new address[](2);
    // trade deadline used for expiration
    uint deadline;

    function receiveFlashLoan(
        IERC20[] memory tokens,
        uint256[] memory amounts,
        uint256[] memory feeAmounts,
        bytes memory data
    ) external override {  
         // Unpack parameters sent from the `flashLoan` function
        (address token0, address token1, uint swapAmount, uint amountETH) = abi.decode(data, (address, address, uint, uint));

            IERC20 token = tokens[0];
            console.log("borrowed amount:", amounts[0]);
            uint256 feeAmount = feeAmounts[0];
            console.log("flashloan fee: ", feeAmount);
            uint test = sushiswap(token1, 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2, amounts[0], amountETH);
            console.log("balacner bal", test);
            test = sushiswapETH(0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2, token0, test, swapAmount);
           console.log("test",test);
            // Return loan
            token.transfer(vault, amounts[0]);
    }

    function flashLoan(
        IERC20[] memory tokens,
        uint256[] memory amounts,
        bytes memory userData,
        address token0,
        address token1
    ) external {
        console.log("start");
        uint256[] memory getAmountForswap = new uint256[](1);
        deadline = now + 100;
        
        address eth = 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2;
        //first amount
        path[0] = eth;
        path[1] = token0;
        console.log("amm");
        uint amountETH = getAmountForSwap(amounts[0], path);
        console.log("amm1",amountETH);
        //second amount
        path[0] = token1;
        path[1] = eth;
        getAmountForswap[0] = getAmountForSwap(amountETH, path);
        console.log("amm2",getAmountForswap[0]);
        
        userData = abi.encode(token0, token1, amounts[0], amountETH);
        IBalancerVault(vault).flashLoan(
            IFlashLoanRecipient(address(this)),
            tokens,
            getAmountForswap,
            userData
        );
    }

    function sushiswap(address token0, address token1, uint amountForSwap, uint amountRequired) public returns(uint){
        console.log("in sushi", amountForSwap,amountRequired);
        path[0] = token0;
        path[1] = token1;
        address pair = sushiSwapRouter.factory();
        pair = IUniswapV2Factory(pair).getPair(token0, token1);
        // create a pointer to the token we are going to sell on sushiswap 
        //IERC20 token = IERC20(token0);
        IERC20 token = IERC20(amountForSwap == 0 ? token1 : token0);
      console.log("balance",token.balanceOf(address(this)));
      token.safeApprove(address(sushiSwapRouter), amountForSwap);
        token.safeApprove(pair, amountForSwap);
      uint all = token.allowance(address(this),pair);
      console.log("all2",all);
        console.log("Approve",address(this));
        uint amountReceived = sushiSwapRouter.swapExactTokensForETH(amountForSwap, amountRequired, path, address(this), deadline)[1];
        console.log("amountR",amountReceived);
        return amountReceived; 
    }

    function sushiswapETH(address token0, address token1, uint amountForSwap, uint amountRequired) public returns(uint){
        console.log("in sushiETH", amountForSwap, amountRequired);
        path[0] = token0;
        path[1] = token1;
        address pair = sushiSwapRouter.factory();
        pair = IUniswapV2Factory(pair).getPair(token0, token1);
        // create a pointer to the token we are going to sell on sushiswap 
        IERC20 token = IERC20(amountForSwap == 0 ? token1 : token0);
      console.log("balance",address(this).balance);
      
        token.safeApprove(pair, 0);
      token.safeApprove(pair, amountForSwap);
        console.log("Approve",address(this));
        uint amountReceived = sushiSwapRouter.swapETHForExactTokens{value:amountForSwap}(amountRequired, path, address(this), deadline)[1];
        console.log("amountR",amountReceived);
        return amountReceived; 
    }

    function getAmountForSwap(uint amountOut, address[] memory paths) public view returns(uint){
        console.log("in get");
        uint[] memory amountsIn = sushiSwapRouter.getAmountsIn(amountOut, paths);
        return amountsIn[0];
    } 
    fallback() external payable { }


}

//0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2

//["0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48"]
//token0borrow-0x5d3a536E4D6DbD6114cc1Ead35777bAB948E3643
//token1seize-0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48

//usdt-0xdAC17F958D2ee523a2206206994597C13D831ec7
//ieur-0x96E61422b6A9bA0e068B6c5ADd4fFaBC6a4aae27
//uniRouter-0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D