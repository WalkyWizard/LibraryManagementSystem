// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

event BookAdded(uint256 indexed id, string title, string author);
event BookBorrowed(uint256 indexed id, address indexed borrower);
event BookReturned(uint256 indexed id, address indexed borrower);
