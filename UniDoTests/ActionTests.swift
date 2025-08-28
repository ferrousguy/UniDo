//
//  ActionTests.swift
//  UniDoTests
//
//  Created by Joben Gohlke on 8/22/25.
//

import XCTest
@testable import UniDo

// MARK: - Action Tests
class ActionTests: XCTestCase {
    var store: TodoStore!
    
    @MainActor
    override func setUp() {
        super.setUp()
        store = TodoStore()
    }
    
    @MainActor
    func testCreateListAction() async {
        // Given
        let action = CreateListAction(
            name: "Test List",
            userId: "user123"
        )
        
        // When
        let result = await action.execute(in: store)
        
        // Then
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.name, "Test List")
        XCTAssertEqual(result?.ownerId, "user123")
        XCTAssertEqual(store.lists.count, 1)
    }
    
    @MainActor
    func testDeleteListActionOwnerCheck() async {
        // Given
        let list = TodoList(name: "Test", ownerId: "owner123")
        store.appendList(list)
        
        let action = DeleteListAction(
            list: list,
            userId: "different123"
        )
        
        // When
        let result = await action.execute(in: store)
        
        // Then
        XCTAssertFalse(result)
        XCTAssertEqual(store.lists.count, 1)
        XCTAssertNotNil(store.lastError)
    }
    
    @MainActor
    func testShareListActionAsync() async {
        // Given
        let list = TodoList(name: "Test", ownerId: "user123")
        store.appendList(list)
        
        let action = ShareListAction(
            list: list,
            withEmail: "friend@example.com",
            userId: "user123"
        )
        
        // When
        let result = await action.execute(in: store)
        
        // Then
        XCTAssertTrue(result)
        
        let updatedList = store.getList(list.id)
        XCTAssertTrue(updatedList?.sharedWith.contains("friend@example.com") ?? false)
    }
    
    @MainActor
    func testToggleTodoAction() async {
        // Given
        var list = TodoList(name: "Test", ownerId: "user123")
        let todo = Todo(title: "Test Todo", isCompleted: false)
        list.todos.append(todo)
        store.appendList(list)
        
        let action = ToggleTodoAction(todo: todo, list: list)
        
        // When
        let result = await action.execute(in: store)
        
        // Then
        XCTAssertTrue(result)
        
        let updatedList = store.getList(list.id)
        let updatedTodo = updatedList?.todos.first { $0.id == todo.id }
        XCTAssertTrue(updatedTodo?.isCompleted ?? false)
    }
}
