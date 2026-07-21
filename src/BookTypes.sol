// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

enum BookStatus {
    Available,
    Borrowed
}

struct Book {
    uint256 id;
    string title;
    string author;
    BookStatus status;
}
