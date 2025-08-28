//
//  ActionDispatcherTests.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/27/25.
//

import XCTest
@testable import UniDo

class ActionDispatcherTests: XCTestCase {
    var dispatcher: ActionDispatcher!
    var store: TodoStore!
    var authService: AuthService!
    
    @MainActor
    override func setUp() async throws {
        try await super.setUp()
        
        store = TodoStore()
        authService = AuthService()
        dispatcher = ActionDispatcher(store: store, authService: authService)
    }
    
    @MainActor
    func testDispatchWithoutAuth() async {
        // Given
        authService.currentUser = nil
        
        let action = CreateListAction(name: "Test", userId: "")
        
        // When
        let result = await dispatcher.dispatch(action)
        
        // Then
        XCTAssertNil(result)
        XCTAssertNotNil(dispatcher.pendingAuthAction)
    }
    
    @MainActor
    func testDispatchWithAuth() async {
        // Given
        authService.currentUser = User(
            email: "test@example.com",
            name: "Test User"
        )
        
        let action = CreateListAction(name: "Test", userId: "")
        
        // When
        let result = await dispatcher.dispatch(action)
        
        // Then
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.name, "Test")
        XCTAssertNil(dispatcher.pendingAuthAction)
        XCTAssertEqual(store.lists.count, 1)
    }
    
    @MainActor
    func testDispatchNonAuthAction() async {
        // Given
        var list = TodoList(name: "Test", ownerId: "user123")
        let todo = Todo(title: "Test Todo")
        list.todos.append(todo)
        store.appendList(list)
        
        let action = ToggleTodoAction(todo: todo, list: list)
        
        // When
        let result = await dispatcher.dispatch(action)
        
        // Then
        XCTAssertTrue(result)
        XCTAssertNil(dispatcher.pendingAuthAction)
    }
}
