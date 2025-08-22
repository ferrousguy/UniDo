# Unidirectional Flow in SwiftUI: Progressive Enhancement Tutorial

## Overview

In this tutorial, we'll build a multi-list todo app with sharing capabilities, progressively enhancing it with unidirectional flow principles. We'll start with vanilla SwiftUI using the modern `@Observable` macro and gradually refactor to add:

1. Environment-based action handling
2. Explicit side effect management
3. Typed actions with protocol conformance
4. Comprehensive unit testing

## Phase 1: Vanilla SwiftUI Foundation

Let's start with a traditional SwiftUI todo app structure using the `@Observable` macro.

### Models

```swift
import Foundation
import SwiftUI
import Observation

// MARK: - Models
struct TodoList: Identifiable, Codable {
    let id = UUID()
    var name: String
    var ownerId: String
    var sharedWith: [String] = []
    var todos: [Todo] = []
    var createdAt = Date()
    
    var isShared: Bool { !sharedWith.isEmpty }
}

struct Todo: Identifiable, Codable {
    let id = UUID()
    var title: String
    var isCompleted: Bool = false
    var createdAt = Date()
}

struct User: Identifiable, Codable {
    let id = UUID()
    var email: String
    var name: String
}
```

### Services with @Observable (Vanilla Approach)

```swift
// MARK: - Auth Service (Vanilla)
@Observable
class AuthService {
    var currentUser: User?
    var isLoading = false
    
    var isLoggedIn: Bool { currentUser != nil }
    
    func login(email: String, password: String) async {
        isLoading = true
        // Simulate API call
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        currentUser = User(email: email, name: "Test User")
        isLoading = false
    }
    
    func logout() {
        currentUser = nil
    }
}

// MARK: - Todo Store (Vanilla)
@Observable
class TodoStore {
    var lists: [TodoList] = []
    var isLoading = false
    var error: String?
    
    private let authService: AuthService
    
    init(authService: AuthService) {
        self.authService = authService
    }
    
    func createList(name: String) {
        guard let user = authService.currentUser else {
            error = "Must be logged in to create lists"
            return
        }
        
        let newList = TodoList(name: name, ownerId: user.id.uuidString)
        lists.append(newList)
    }
    
    func deleteList(_ list: TodoList) {
        guard let user = authService.currentUser,
              list.ownerId == user.id.uuidString else {
            error = "Can only delete your own lists"
            return
        }
        
        lists.removeAll { $0.id == list.id }
    }
    
    func shareList(_ list: TodoList, withEmail email: String) async {
        guard authService.currentUser != nil else {
            error = "Must be logged in to share"
            return
        }
        
        isLoading = true
        // Simulate API call
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        if let index = lists.firstIndex(where: { $0.id == list.id }) {
            lists[index].sharedWith.append(email)
        }
        isLoading = false
    }
    
    func addTodo(to list: TodoList, title: String) {
        guard authService.currentUser != nil else {
            error = "Must be logged in"
            return
        }
        
        if let index = lists.firstIndex(where: { $0.id == list.id }) {
            let todo = Todo(title: title)
            lists[index].todos.append(todo)
        }
    }
    
    func toggleTodo(_ todo: Todo, in list: TodoList) {
        guard let listIndex = lists.firstIndex(where: { $0.id == list.id }),
              let todoIndex = lists[listIndex].todos.firstIndex(where: { $0.id == todo.id }) else {
            return
        }
        
        lists[listIndex].todos[todoIndex].isCompleted.toggle()
    }
}
```

### Views (Vanilla)

```swift
// MARK: - Views (Vanilla)
struct ContentView: View {
    @State private var authService = AuthService()
    @State private var todoStore: TodoStore
    
    init() {
        let auth = AuthService()
        self._authService = State(initialValue: auth)
        self._todoStore = State(initialValue: TodoStore(authService: auth))
    }
    
    var body: some View {
        Group {
            if authService.isLoggedIn {
                TodoListsView()
                    .environment(authService)
                    .environment(todoStore)
            } else {
                LoginView()
                    .environment(authService)
            }
        }
    }
}

struct LoginView: View {
    @Environment(AuthService.self) var authService
    @State private var email = ""
    @State private var password = ""
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Login")
                .font(.largeTitle)
            
            TextField("Email", text: $email)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
            
            SecureField("Password", text: $password)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            
            Button("Login") {
                Task {
                    await authService.login(email: email, password: password)
                }
            }
            .disabled(authService.isLoading)
        }
        .padding()
    }
}

struct TodoListsView: View {
    @Environment(TodoStore.self) var todoStore
    @Environment(AuthService.self) var authService
    @State private var showingCreateList = false
    @State private var newListName = ""
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(todoStore.lists) { list in
                    NavigationLink(destination: TodoListDetailView(list: list)) {
                        TodoListRow(list: list)
                    }
                }
                .onDelete { indexSet in
                    indexSet.forEach { index in
                        todoStore.deleteList(todoStore.lists[index])
                    }
                }
            }
            .navigationTitle("Todo Lists")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add List") {
                        showingCreateList = true
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Logout") {
                        authService.logout()
                    }
                }
            }
            .alert("New List", isPresented: $showingCreateList) {
                TextField("List name", text: $newListName)
                Button("Create") {
                    todoStore.createList(name: newListName)
                    newListName = ""
                }
                Button("Cancel", role: .cancel) {
                    newListName = ""
                }
            }
        }
    }
}

struct TodoListDetailView: View {
    let list: TodoList
    @Environment(TodoStore.self) var todoStore
    @Environment(AuthService.self) var authService
    
    @State private var newTodoTitle = ""
    @State private var showingShareSheet = false
    @State private var shareEmail = ""
    @State private var showingError = false
    
    var body: some View {
        List {
            Section("Todos") {
                ForEach(list.todos) { todo in
                    HStack {
                        Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(todo.isCompleted ? .green : .gray)
                            .onTapGesture {
                                todoStore.toggleTodo(todo, in: list)
                            }
                        
                        Text(todo.title)
                            .strikethrough(todo.isCompleted)
                            .foregroundColor(todo.isCompleted ? .gray : .primary)
                    }
                }
                
                HStack {
                    TextField("Add new todo", text: $newTodoTitle)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    Button("Add") {
                        if !newTodoTitle.isEmpty {
                            todoStore.addTodo(to: list, title: newTodoTitle)
                            newTodoTitle = ""
                        }
                    }
                    .disabled(newTodoTitle.isEmpty)
                }
            }
            
            if list.isShared {
                Section("Shared With") {
                    ForEach(list.sharedWith, id: \.self) { email in
                        HStack {
                            Image(systemName: "person.circle")
                                .foregroundColor(.blue)
                            Text(email)
                        }
                    }
                }
            }
        }
        .navigationTitle(list.name)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showingShareSheet = true
                }) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .alert("Share List", isPresented: $showingShareSheet) {
            TextField("Email address", text: $shareEmail)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
            
            Button("Share") {
                Task {
                    await todoStore.shareList(list, withEmail: shareEmail)
                    shareEmail = ""
                }
            }
            Button("Cancel", role: .cancel) {
                shareEmail = ""
            }
        } message: {
            Text("Enter the email address of the person you want to share this list with.")
        }
        .alert("Error", isPresented: $showingError) {
            Button("OK") { }
        } message: {
            Text(todoStore.error ?? "An error occurred")
        }
        .onChange(of: todoStore.error) { _, newValue in
            showingError = newValue != nil
        }
    }
}

struct TodoListRow: View {
    let list: TodoList
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(list.name)
                .font(.headline)
            
            HStack {
                if list.isShared {
                    Label("Shared", systemImage: "person.2.fill")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
                
                Text("\(list.todos.count) items")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if list.todos.filter({ $0.isCompleted }).count > 0 {
                    Text("• \(list.todos.filter({ $0.isCompleted }).count) completed")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }
        }
        .padding(.vertical, 2)
    }
}
```

### Problems with Vanilla Approach

1. **Auth checks scattered** - Each method checks authentication individually
2. **Error handling is inconsistent** - Some methods set error, others don't
3. **Hard to test** - Business logic mixed with view model state
4. **Side effects are implicit** - Network calls happen inline

## Phase 2: Environment-Based Action Handling

Let's refactor to centralize authentication enforcement.

### Action Environment

```swift
// MARK: - Action Environment
struct ActionEnvironment {
    var requireAuth: RequireAuth
    var performAsync: PerformAsync
}

struct RequireAuth {
    var isLoggedIn: () -> Bool
    var onAuthRequired: () -> Void
    
    func callAsFunction(_ action: () -> Void) {
        if isLoggedIn() {
            action()
        } else {
            onAuthRequired()
        }
    }
    
    func callAsFunction<T>(_ action: () -> T?) -> T? {
        if isLoggedIn() {
            return action()
        } else {
            onAuthRequired()
            return nil
        }
    }
}

struct PerformAsync {
    func callAsFunction(_ action: @escaping () async -> Void) {
        Task {
            await action()
        }
    }
}

// Environment Keys
private struct RequireAuthKey: EnvironmentKey {
    static let defaultValue = RequireAuth(
        isLoggedIn: { false },
        onAuthRequired: { }
    )
}

private struct PerformAsyncKey: EnvironmentKey {
    static let defaultValue = PerformAsync()
}

extension EnvironmentValues {
    var requireAuth: RequireAuth {
        get { self[RequireAuthKey.self] }
        set { self[RequireAuthKey.self] = newValue }
    }
    
    var performAsync: PerformAsync {
        get { self[PerformAsyncKey.self] }
        set { self[PerformAsyncKey.self] = newValue }
    }
}
```

### Refactored Store with Action Environment

```swift
// MARK: - Refactored Todo Store
@Observable
class TodoStoreV2 {
    var lists: [TodoList] = []
    var isLoading = false
    var lastError: String?
    
    // Actions now return results for better testing
    func createList(name: String, userId: String) -> TodoList? {
        let newList = TodoList(
            name: name,
            ownerId: userId
        )
        lists.append(newList)
        return newList
    }
    
    func deleteList(_ list: TodoList, userId: String) -> Bool {
        guard list.ownerId == userId else {
            lastError = "Can only delete your own lists"
            return false
        }
        
        lists.removeAll { $0.id == list.id }
        return true
    }
    
    func shareList(_ list: TodoList, withEmail email: String) async -> Bool {
        isLoading = true
        defer { isLoading = false }
        
        // Simulate API call
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        if let index = lists.firstIndex(where: { $0.id == list.id }) {
            lists[index].sharedWith.append(email)
            return true
        }
        return false
    }
    
    func addTodo(to list: TodoList, title: String) -> Todo? {
        guard let index = lists.firstIndex(where: { $0.id == list.id }) else {
            return nil
        }
        
        let todo = Todo(title: title)
        lists[index].todos.append(todo)
        return todo
    }
    
    func toggleTodo(_ todo: Todo, in list: TodoList) -> Bool {
        guard let listIndex = lists.firstIndex(where: { $0.id == list.id }),
              let todoIndex = lists[listIndex].todos.firstIndex(where: { $0.id == todo.id }) else {
            return false
        }
        
        lists[listIndex].todos[todoIndex].isCompleted.toggle()
        return true
    }
}
```

### Views with Environment Actions

```swift
// MARK: - Enhanced Views
struct ContentViewV2: View {
    @State private var authService = AuthService()
    @State private var todoStore = TodoStoreV2()
    @State private var showAuthRequired = false
    
    var body: some View {
        Group {
            if authService.isLoggedIn {
                TodoListsViewV2()
                    .environment(todoStore)
                    .environment(authService)
            } else {
                LoginView()
                    .environment(authService)
            }
        }
        .environment(\.requireAuth, RequireAuth(
            isLoggedIn: { authService.isLoggedIn },
            onAuthRequired: { showAuthRequired = true }
        ))
        .alert("Login Required", isPresented: $showAuthRequired) {
            Button("OK") { }
        } message: {
            Text("You must be logged in to perform this action")
        }
    }
}

struct TodoListsViewV2: View {
    @Environment(TodoStoreV2.self) var todoStore
    @Environment(AuthService.self) var authService
    @Environment(\.requireAuth) var requireAuth
    @Environment(\.performAsync) var performAsync
    
    @State private var showingCreateList = false
    @State private var newListName = ""
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(todoStore.lists) { list in
                    NavigationLink(destination: TodoListDetailViewV2(list: list)) {
                        TodoListRow(list: list)
                    }
                }
                .onDelete { indexSet in
                    requireAuth {
                        guard let user = authService.currentUser else { return }
                        indexSet.forEach { index in
                            _ = todoStore.deleteList(
                                todoStore.lists[index],
                                userId: user.id.uuidString
                            )
                        }
                    }
                }
            }
            .navigationTitle("Todo Lists")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add List") {
                        requireAuth {
                            showingCreateList = true
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Logout") {
                        authService.logout()
                    }
                }
            }
            .alert("New List", isPresented: $showingCreateList) {
                TextField("List name", text: $newListName)
                Button("Create") {
                    requireAuth {
                        guard let user = authService.currentUser else { return }
                        _ = todoStore.createList(
                            name: newListName,
                            userId: user.id.uuidString
                        )
                        newListName = ""
                    }
                }
                Button("Cancel", role: .cancel) {
                    newListName = ""
                }
            }
        }
    }
}

struct TodoListDetailViewV2: View {
    let list: TodoList
    @Environment(TodoStoreV2.self) var todoStore
    @Environment(AuthService.self) var authService
    @Environment(\.requireAuth) var requireAuth
    @Environment(\.performAsync) var performAsync
    
    @State private var newTodoTitle = ""
    @State private var showingShareSheet = false
    @State private var shareEmail = ""
    
    var body: some View {
        List {
            Section("Todos") {
                ForEach(list.todos) { todo in
                    HStack {
                        Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(todo.isCompleted ? .green : .gray)
                            .onTapGesture {
                                _ = todoStore.toggleTodo(todo, in: list)
                            }
                        
                        Text(todo.title)
                            .strikethrough(todo.isCompleted)
                            .foregroundColor(todo.isCompleted ? .gray : .primary)
                    }
                }
                
                HStack {
                    TextField("Add new todo", text: $newTodoTitle)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    Button("Add") {
                        requireAuth {
                            if !newTodoTitle.isEmpty {
                                _ = todoStore.addTodo(to: list, title: newTodoTitle)
                                newTodoTitle = ""
                            }
                        }
                    }
                    .disabled(newTodoTitle.isEmpty)
                }
            }
            
            if list.isShared {
                Section("Shared With") {
                    ForEach(list.sharedWith, id: \.self) { email in
                        HStack {
                            Image(systemName: "person.circle")
                                .foregroundColor(.blue)
                            Text(email)
                        }
                    }
                }
            }
        }
        .navigationTitle(list.name)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Share") {
                    requireAuth {
                        showingShareSheet = true
                    }
                }
            }
        }
        .alert("Share List", isPresented: $showingShareSheet) {
            TextField("Email address", text: $shareEmail)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
            
            Button("Share") {
                performAsync {
                    await todoStore.shareList(list, withEmail: shareEmail)
                    shareEmail = ""
                }
            }
            Button("Cancel", role: .cancel) {
                shareEmail = ""
            }
        } message: {
            Text("Enter the email address of the person you want to share this list with.")
        }
    }
}
```

## Phase 3: Typed Actions with Protocol Conformance

Now let's make our actions explicit types with clear requirements.

### Action Protocols

```swift
// MARK: - Action Protocols
protocol Action {
    associatedtype Result
    func execute(in store: TodoStoreV3) async -> Result
}

protocol AuthRequiredAction: Action {
    var userId: String { get }
}

protocol AsyncAction: Action {
    func executeAsync(in store: TodoStoreV3) async -> Result
}

// MARK: - Concrete Actions
struct CreateListAction: AuthRequiredAction {
    let name: String
    let userId: String
    
    func execute(in store: TodoStoreV3) async -> TodoList? {
        let newList = TodoList(name: name, ownerId: userId)
        await store.appendList(newList)
        return newList
    }
}

struct DeleteListAction: AuthRequiredAction {
    let list: TodoList
    let userId: String
    
    func execute(in store: TodoStoreV3) async -> Bool {
        guard list.ownerId == userId else {
            await store.setError("Can only delete your own lists")
            return false
        }
        
        await store.removeList(list)
        return true
    }
}

struct ShareListAction: AuthRequiredAction, AsyncAction {
    let list: TodoList
    let withEmail: String
    let userId: String
    
    func execute(in store: TodoStoreV3) async -> Bool {
        return await executeAsync(in: store)
    }
    
    func executeAsync(in store: TodoStoreV3) async -> Bool {
        await store.setLoading(true)
        defer { Task { await store.setLoading(false) } }
        
        // Simulate API call
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        var updatedList = list
        updatedList.sharedWith.append(withEmail)
        await store.updateList(updatedList)
        return true
    }
}

struct AddTodoAction: AuthRequiredAction {
    let list: TodoList
    let title: String
    let userId: String
    
    func execute(in store: TodoStoreV3) async -> Todo? {
        let todo = Todo(title: title)
        var updatedList = list
        updatedList.todos.append(todo)
        await store.updateList(updatedList)
        return todo
    }
}

struct ToggleTodoAction: Action {
    let todo: Todo
    let list: TodoList
    
    func execute(in store: TodoStoreV3) async -> Bool {
        guard var updatedList = await store.getList(list.id),
              let todoIndex = updatedList.todos.firstIndex(where: { $0.id == todo.id }) else {
            return false
        }
        
        updatedList.todos[todoIndex].isCompleted.toggle()
        await store.updateList(updatedList)
        return true
    }
}
```

### Action Dispatcher

```swift
// MARK: - Action Dispatcher
@Observable
@MainActor
class ActionDispatcher {
    private let store: TodoStoreV3
    private let authService: AuthService
    
    var pendingAuthAction: (any Action)?
    var isExecuting = false
    
    init(store: TodoStoreV3, authService: AuthService) {
        self.store = store
        self.authService = authService
    }
    
    func dispatch<A: Action>(_ action: A) async -> A.Result {
        isExecuting = true
        defer { isExecuting = false }
        
        // Check auth requirement
        if let authAction = action as? any AuthRequiredAction {
            guard let user = authService.currentUser else {
                pendingAuthAction = action
                // Return appropriate default value
                if A.Result.self == Bool.self {
                    return false as! A.Result
                } else if A.Result.self == Optional<TodoList>.self {
                    return nil as! A.Result
                } else if A.Result.self == Optional<Todo>.self {
                    return nil as! A.Result
                }
                fatalError("Unhandled return type")
            }
            
            // Create new action with userId
            if let createAction = action as? CreateListAction {
                let authedAction = CreateListAction(
                    name: createAction.name,
                    userId: user.id.uuidString
                )
                return await authedAction.execute(in: store) as! A.Result
            } else if let deleteAction = action as? DeleteListAction {
                let authedAction = DeleteListAction(
                    list: deleteAction.list,
                    userId: user.id.uuidString
                )
                return await authedAction.execute(in: store) as! A.Result
            } else if let shareAction = action as? ShareListAction {
                let authedAction = ShareListAction(
                    list: shareAction.list,
                    withEmail: shareAction.withEmail,
                    userId: user.id.uuidString
                )
                return await authedAction.execute(in: store) as! A.Result
            } else if let addAction = action as? AddTodoAction {
                let authedAction = AddTodoAction(
                    list: addAction.list,
                    title: addAction.title,
                    userId: user.id.uuidString
                )
                return await authedAction.execute(in: store) as! A.Result
            }
        }
        
        return await action.execute(in: store)
    }
    
    func retryPendingAction() async {
        guard let action = pendingAuthAction else { return }
        pendingAuthAction = nil
        
        // This would need proper implementation based on action type
        // For brevity, showing the pattern only
    }
}
```

### Enhanced Store for Actions

```swift
// MARK: - Store V3 with Action Support
@Observable
@MainActor
class TodoStoreV3 {
    private(set) var lists: [TodoList] = []
    private(set) var isLoading = false
    private(set) var lastError: String?
    
    func appendList(_ list: TodoList) {
        lists.append(list)
    }
    
    func removeList(_ list: TodoList) {
        lists.removeAll { $0.id == list.id }
    }
    
    func updateList(_ list: TodoList) {
        if let index = lists.firstIndex(where: { $0.id == list.id }) {
            lists[index] = list
        }
    }
    
    func getList(_ id: UUID) -> TodoList? {
        lists.first { $0.id == id }
    }
    
    func setLoading(_ loading: Bool) {
        isLoading = loading
    }
    
    func setError(_ error: String?) {
        lastError = error
    }
}
```

### Views with Typed Actions

```swift
// MARK: - Views with Typed Actions
struct ContentViewV3: View {
    @State private var authService = AuthService()
    @State private var store = TodoStoreV3()
    @State private var dispatcher: ActionDispatcher
    
    init() {
        let auth = AuthService()
        let store = TodoStoreV3()
        let dispatcher = ActionDispatcher(store: store, authService: auth)
        
        self._authService = State(initialValue: auth)
        self._store = State(initialValue: store)
        self._dispatcher = State(initialValue: dispatcher)
    }
    
    var body: some View {
        Group {
            if authService.isLoggedIn {
                TodoListsViewV3()
                    .environment(store)
                    .environment(dispatcher)
                    .environment(authService)
            } else {
                LoginView()
                    .environment(authService)
            }
        }
        .alert("Authentication Required", 
               isPresented: .constant(dispatcher.pendingAuthAction != nil)) {
            Button("Login") {
                // Navigate to login
            }
            Button("Cancel", role: .cancel) {
                dispatcher.pendingAuthAction = nil
            }
        }
    }
}

struct TodoListsViewV3: View {
    @Environment(TodoStoreV3.self) var store
    @Environment(ActionDispatcher.self) var dispatcher
    @Environment(AuthService.self) var authService
    
    @State private var showingCreateList = false
    @State private var newListName = ""
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(store.lists) { list in
                    NavigationLink(destination: TodoListDetailViewV3(list: list)) {
                        TodoListRow(list: list)
                    }
                }
                .onDelete { indexSet in
                    indexSet.forEach { index in
                        let list = store.lists[index]
                        Task {
                            await dispatcher.dispatch(
                                DeleteListAction(
                                    list: list,
                                    userId: "" // Will be filled by dispatcher
                                )
                            )
                        }
                    }
                }
            }
            .navigationTitle("Todo Lists")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add List") {
                        showingCreateList = true
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Logout") {
                        authService.logout()
                    }
                }
            }
            .alert("New List", isPresented: $showingCreateList) {
                TextField("List name", text: $newListName)
                Button("Create") {
                    Task {
                        await dispatcher.dispatch(
                            CreateListAction(
                                name: newListName,
                                userId: "" // Will be filled by dispatcher
                            )
                        )
                        newListName = ""
                    }
                }
                Button("Cancel", role: .cancel) {
                    newListName = ""
                }
            }
            .overlay {
                if dispatcher.isExecuting {
                    ProgressView()
                        .scaleEffect(1.5)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.2))
                }
            }
        }
    }
}

struct TodoListDetailViewV3: View {
    let list: TodoList
    @Environment(TodoStoreV3.self) var store
    @Environment(ActionDispatcher.self) var dispatcher
    
    @State private var newTodoTitle = ""
    @State private var showingShare = false
    @State private var shareEmail = ""
    
    // Find the current version of the list from the store
    private var currentList: TodoList {
        store.lists.first { $0.id == list.id } ?? list
    }
    
    var body: some View {
        List {
            Section("Todos") {
                ForEach(currentList.todos) { todo in
                    HStack {
                        Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(todo.isCompleted ? .green : .gray)
                            .onTapGesture {
                                Task {
                                    await dispatcher.dispatch(
                                        ToggleTodoAction(todo: todo, list: currentList)
                                    )
                                }
                            }
                        
                        Text(todo.title)
                            .strikethrough(todo.isCompleted)
                            .foregroundColor(todo.isCompleted ? .gray : .primary)
                    }
                }
                
                HStack {
                    TextField("New todo", text: $newTodoTitle)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    Button("Add") {
                        Task {
                            await dispatcher.dispatch(
                                AddTodoAction(
                                    list: currentList,
                                    title: newTodoTitle,
                                    userId: ""
                                )
                            )
                            newTodoTitle = ""
                        }
                    }
                    .disabled(newTodoTitle.isEmpty)
                }
            }
            
            if currentList.isShared {
                Section("Shared With") {
                    ForEach(currentList.sharedWith, id: \.self) { email in
                        HStack {
                            Image(systemName: "person.circle")
                                .foregroundColor(.blue)
                            Text(email)
                        }
                    }
                }
            }
        }
        .navigationTitle(currentList.name)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Share") {
                    showingShare = true
                }
            }
        }
        .alert("Share List", isPresented: $showingShare) {
            TextField("Email", text: $shareEmail)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
            
            Button("Share") {
                Task {
                    await dispatcher.dispatch(
                        ShareListAction(
                            list: currentList,
                            withEmail: shareEmail,
                            userId: ""
                        )
                    )
                    shareEmail = ""
                }
            }
            Button("Cancel", role: .cancel) {
                shareEmail = ""
            }
        } message: {
            Text("Enter the email address of the person you want to share this list with.")
        }
    }
}
```

## Phase 4: Unit Testing

Now let's add comprehensive tests to demonstrate the testability benefits.

### Testing Actions

```swift
import XCTest
@testable import YourApp

// MARK: - Action Tests
class ActionTests: XCTestCase {
    var store: TodoStoreV3!
    
    @MainActor
    override func setUp() {
        super.setUp()
        store = TodoStoreV3()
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
        await store.appendList(list)
        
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
        await store.appendList(list)
        
        let action = ShareListAction(
            list: list,
            withEmail: "friend@example.com",
            userId: "user123"
        )
        
        // When
        let result = await action.execute(in: store)
        
        // Then
        XCTAssertTrue(result)
        
        let updatedList = await store.getList(list.id)
        XCTAssertTrue(updatedList?.sharedWith.contains("friend@example.com") ?? false)
    }
    
    @MainActor
    func testToggleTodoAction() async {
        // Given
        var list = TodoList(name: "Test", ownerId: "user123")
        let todo = Todo(title: "Test Todo", isCompleted: false)
        list.todos.append(todo)
        await store.appendList(list)
        
        let action = ToggleTodoAction(todo: todo, list: list)
        
        // When
        let result = await action.execute(in: store)
        
        // Then
        XCTAssertTrue(result)
        
        let updatedList = await store.getList(list.id)
        let updatedTodo = updatedList?.todos.first { $0.id == todo.id }
        XCTAssertTrue(updatedTodo?.isCompleted ?? false)
    }
}
```

### Testing Action Dispatcher

```swift
// MARK: - Dispatcher Tests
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
```

### Testing Store Isolation

```swift
// MARK: - Store Isolation Tests
class StoreIsolationTests: XCTestCase {
    @MainActor
    func testStoreStateIsolation() async {
        // This demonstrates how the store is now just a data container
        // All business logic is in actions
        
        let store = TodoStoreV3()
        
        // Store only has simple data operations
        let list = TodoList(name: "Test", ownerId: "user123")
        await store.appendList(list)
        
        XCTAssertEqual(store.lists.count, 1)
        
        await store.removeList(list)
        XCTAssertEqual(store.lists.count, 0)
    }
    
    @MainActor
    func testStoreLoadingState() async {
        let store = TodoStoreV3()
        
        XCTAssertFalse(store.isLoading)
        
        await store.setLoading(true)
        XCTAssertTrue(store.isLoading)
        
        await store.setLoading(false)
        XCTAssertFalse(store.isLoading)
    }
}
```

### Testing Environment Injection

```swift
// MARK: - Environment Tests
class EnvironmentTests: XCTestCase {
    func testRequireAuthEnvironment() {
        // Given
        var authCheckCalled = false
        var authRequiredCalled = false
        var actionExecuted = false
        
        let requireAuth = RequireAuth(
            isLoggedIn: {
                authCheckCalled = true
                return false
            },
            onAuthRequired: {
                authRequiredCalled = true
            }
        )
        
        // When
        requireAuth {
            actionExecuted = true
        }
        
        // Then
        XCTAssertTrue(authCheckCalled)
        XCTAssertTrue(authRequiredCalled)
        XCTAssertFalse(actionExecuted)
    }
    
    func testRequireAuthWithLogin() {
        // Given
        var actionExecuted = false
        
        let requireAuth = RequireAuth(
            isLoggedIn: { true },
            onAuthRequired: { }
        )
        
        // When
        requireAuth {
            actionExecuted = true
        }
        
        // Then
        XCTAssertTrue(actionExecuted)
    }
    
    func testRequireAuthReturningValue() {
        // Given
        let requireAuth = RequireAuth(
            isLoggedIn: { true },
            onAuthRequired: { }
        )
        
        // When
        let result: String? = requireAuth {
            return "Success"
        }
        
        // Then
        XCTAssertEqual(result, "Success")
    }
}
```

## Key Takeaways

### 1. Progressive Enhancement Benefits
- Started with working vanilla SwiftUI using `@Observable`
- Each refactor maintained functionality while improving architecture
- Easy to adopt incrementally in existing apps
- Modern Swift concurrency patterns throughout

### 2. Unidirectional Flow Advantages
- **Predictability**: Actions flow in one direction through the system
- **Testability**: Business logic separated from UI and easily testable
- **Maintainability**: Clear separation of concerns
- **Debugging**: Can log/track all actions in one place

### 3. @Observable Benefits Over ObservableObject
- Simpler syntax with automatic observation
- No need for `@Published` property wrappers
- Works seamlessly with `@State` and `@Environment`
- Better performance with granular updates

### 4. Practical Applications for Production Apps

#### Authentication Enforcement
- Centralized auth checking via environment
- No scattered auth checks throughout codebase
- Easy to add auth to new features

#### Async Operations
- Explicit async actions with loading states
- Consistent error handling
- Easy to test async flows

#### State Management
- Clear ownership of state changes
- Predictable state updates
- Easy to track what changed and why

### 5. Testing Benefits
- Actions are pure functions (given state, produce result)
- Easy to test business logic in isolation
- Can test complex flows without UI
- Async testing is straightforward with async/await

## Next Steps

1. **Add More Action Types**: Consider actions for filtering, sorting, searching
2. **Add Action Middleware**: Logging, analytics, persistence
3. **Action Composition**: Combine multiple actions into workflows
4. **Move Toward Reducer**: Next tutorial could show full reducer pattern

## Conclusion

This progressive approach lets you adopt unidirectional flow principles without a full rewrite. Start with environment-based helpers, move to typed actions, and eventually consider a full reducer pattern. Each step improves testability and maintainability while keeping your app functional.

The combination of `@Observable` and unidirectional flow patterns provides a modern, efficient architecture that's both powerful and easy to understand. The key insight: You don't need a framework to benefit from unidirectional flow. The principles can enhance your existing SwiftUI apps today.