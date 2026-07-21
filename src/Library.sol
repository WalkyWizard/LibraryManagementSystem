// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "./BookTypes.sol";
import "./LibraryEvents.sol";
import "./LibraryErrors.sol";

contract Library {
    uint256 private _nextBookId = 1;
    mapping(uint256 => Book) private _books;
    mapping(uint256 => address) private _borrowers;

    modifier bookExists(uint256 id) {
        if (id == 0 || id >= _nextBookId) {
            revert BookNotFound(id);
        }
        _;
    }

    modifier bookAvailable(uint256 id) {
        if (_books[id].status != BookStatus.Available) {
            revert BookAlreadyBorrowed(id);
        }
        _;
    }

    modifier bookBorrowed(uint256 id) {
        if (_books[id].status != BookStatus.Borrowed) {
            revert BookAlreadyInLibrary(id);
        }
        _;
    }

    function addBook(string calldata title, string calldata author) external returns (uint256) {
        uint256 id = _nextBookId;
        _books[id] = Book({
            id: id,
            title: title,
            author: author,
            status: BookStatus.Available
        });
        _nextBookId++;

        emit BookAdded(id, title, author);
        return id;
    }

    function getBook(uint256 id) external view bookExists(id) returns (Book memory) {
        return _books[id];
    }

    function borrowBook(uint256 id) external bookExists(id) bookAvailable(id) {
        _books[id].status = BookStatus.Borrowed;
        _borrowers[id] = msg.sender;

        emit BookBorrowed(id, msg.sender);
    }

    function returnBook(uint256 id) external bookExists(id) bookBorrowed(id) {
        address borrower = _borrowers[id];
        _books[id].status = BookStatus.Available;
        _borrowers[id] = address(0);

        emit BookReturned(id, borrower);
    }

    function getBookCount() external view returns (uint256) {
        return _nextBookId - 1;
    }

    function getAllBooks() external view returns (Book[] memory) {
        uint256 count = _nextBookId - 1;
        Book[] memory allBooks = new Book[](count);
        for (uint256 i = 0; i < count; i++) {
            allBooks[i] = _books[i + 1];
        }
        return allBooks;
    }
}
