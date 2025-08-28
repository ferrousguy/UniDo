//
//  StoreIsolationTests.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/27/25.
//

import XCTest
@testable import UniDo

class StoreIsolationTests: XCTestCase {
  @MainActor
  func testStoreStateIsolation() async {
    // This demonstrates how the store is now just a data container
    // All business logic is in actions
    
    let store = TodoStore()
    
    // Store only has simple data operations
    let list = TodoList(name: "Test", ownerId: "user123")
    store.appendList(list)
    
    XCTAssertEqual(store.lists.count, 1)
    
    store.removeList(list)
    XCTAssertEqual(store.lists.count, 0)
  }
  
  @MainActor
  func testStoreLoadingState() async {
    let store = TodoStore()
    
    XCTAssertFalse(store.isLoading)
    
    store.setLoading(true)
    XCTAssertTrue(store.isLoading)
    
    store.setLoading(false)
    XCTAssertFalse(store.isLoading)
  }
}
