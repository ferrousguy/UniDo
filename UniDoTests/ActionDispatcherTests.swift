class ActionDispatcherTests: XCTestCase {
    var dispatcher: ActionDispatcher!
    var store: TodoStoreV3!
    var authService: AuthService!
    
    @MainActor
    override func setUp() async throws {
        try await super.setUp()
        
        store = TodoStoreV3()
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
        await store.appendList(list)
        
        let action = ToggleTodoAction(todo: todo, list: list)
        
        // When
        let result = await dispatcher.dispatch(action)
        
        // Then
        XCTAssertTrue(result)
        XCTAssertNil(dispatcher.pendingAuthAction)
    }
}