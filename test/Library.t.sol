// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import "forge-std/Test.sol";
import "../src/Library.sol";
import "../src/BookTypes.sol";
import "../src/LibraryErrors.sol";
import "../src/LibraryEvents.sol";

contract LibraryTest is Test {
    Library public libraryInstance;
    address public user1 = address(0x111);
    address public user2 = address(0x222);

    function setUp() public {
        libraryInstance = new Library();
    }

    function testAddBook() public {
        vm.expectEmit(true, true, true, true);
        emit BookAdded(1, "The Hobbit", "J.R.R. Tolkien");

        uint256 id = libraryInstance.addBook("The Hobbit", "J.R.R. Tolkien");
        assertEq(id, 1);
        assertEq(libraryInstance.getBookCount(), 1);

        Book memory book = libraryInstance.getBook(id);
        assertEq(book.id, 1);
        assertEq(book.title, "The Hobbit");
        assertEq(book.author, "J.R.R. Tolkien");
        assertTrue(book.status == BookStatus.Available);
    }

    function testGetBookInfo() public {
        uint256 id1 = libraryInstance.addBook("The Hobbit", "J.R.R. Tolkien");
        uint256 id2 = libraryInstance.addBook("1984", "George Orwell");

        Book memory book1 = libraryInstance.getBook(id1);
        assertEq(book1.title, "The Hobbit");
        assertEq(book1.author, "J.R.R. Tolkien");

        Book memory book2 = libraryInstance.getBook(id2);
        assertEq(book2.title, "1984");
        assertEq(book2.author, "George Orwell");
    }

    function testBorrowBook() public {
        uint256 id = libraryInstance.addBook("The Hobbit", "J.R.R. Tolkien");

        vm.expectEmit(true, true, true, true);
        emit BookBorrowed(id, user1);

        vm.prank(user1);
        libraryInstance.borrowBook(id);

        Book memory book = libraryInstance.getBook(id);
        assertTrue(book.status == BookStatus.Borrowed);
    }

    function testReturnBook() public {
        uint256 id = libraryInstance.addBook("The Hobbit", "J.R.R. Tolkien");

        vm.prank(user1);
        libraryInstance.borrowBook(id);

        vm.expectEmit(true, true, true, true);
        emit BookReturned(id, user1);

        vm.prank(user2);
        libraryInstance.returnBook(id);

        Book memory book = libraryInstance.getBook(id);
        assertTrue(book.status == BookStatus.Available);
    }

    function testBorrowNonexistentBook() public {
        vm.expectRevert(abi.encodeWithSelector(BookNotFound.selector, 999));
        libraryInstance.borrowBook(999);
    }

    function testReturnNonexistentBook() public {
        vm.expectRevert(abi.encodeWithSelector(BookNotFound.selector, 999));
        libraryInstance.returnBook(999);
    }

    function testGetNonexistentBook() public {
        vm.expectRevert(abi.encodeWithSelector(BookNotFound.selector, 999));
        libraryInstance.getBook(999);
    }

    function testAttemptBorrowAlreadyBorrowed() public {
        uint256 id = libraryInstance.addBook("The Hobbit", "J.R.R. Tolkien");

        vm.prank(user1);
        libraryInstance.borrowBook(id);

        vm.expectRevert(abi.encodeWithSelector(BookAlreadyBorrowed.selector, id));
        vm.prank(user2);
        libraryInstance.borrowBook(id);
    }

    function testAttemptReturnAlreadyInLibrary() public {
        uint256 id = libraryInstance.addBook("The Hobbit", "J.R.R. Tolkien");

        vm.expectRevert(abi.encodeWithSelector(BookAlreadyInLibrary.selector, id));
        libraryInstance.returnBook(id);
    }

    function testGetBookCount() public {
        assertEq(libraryInstance.getBookCount(), 0);

        libraryInstance.addBook("Book 1", "Author 1");
        assertEq(libraryInstance.getBookCount(), 1);

        libraryInstance.addBook("Book 2", "Author 2");
        assertEq(libraryInstance.getBookCount(), 2);
    }

    function testGetAllBooks() public {
        libraryInstance.addBook("The Hobbit", "J.R.R. Tolkien");
        libraryInstance.addBook("1984", "George Orwell");
        libraryInstance.addBook("Animal Farm", "George Orwell");

        Book[] memory books = libraryInstance.getAllBooks();
        assertEq(books.length, 3);
        assertEq(books[0].title, "The Hobbit");
        assertEq(books[1].title, "1984");
        assertEq(books[2].title, "Animal Farm");
    }
}
