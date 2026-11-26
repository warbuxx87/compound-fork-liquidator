# Compound Fork Liquidator

> Liquidator for Compound forks, extended with Balancer V2 flash loans and multi-asset (forex) support. Solidity.

<p>
<img src="https://img.shields.io/badge/Solidity-363636?style=flat-square&logo=solidity&logoColor=white" alt="Solidity" />
<img src="https://img.shields.io/badge/Uniswap-FF007A?style=flat-square&logo=uniswap&logoColor=white" alt="Uniswap" />
</p>

An extension of [compound-liquidator](https://github.com/warbuxx87/compound-liquidator) that targets Compound forks and adds Balancer V2 vault flash loans as a funding source.

## How it works

- `Liquidator.sol` handles liquidation, and `balancer.sol` is a `IFlashLoanRecipient` that sources funds from the Balancer vault.

## Stack

Solidity, Uniswap

## Running locally

Compile with your Solidity toolchain of choice.

## Credits

Built at Alkemi by Preethi Senthil (2022).

---
<sub>Part of <a href="https://github.com/warbuxx87">Ryan Breen's</a> work · <a href="https://www.linkedin.com/in/breen-ryan/">LinkedIn</a></sub>
