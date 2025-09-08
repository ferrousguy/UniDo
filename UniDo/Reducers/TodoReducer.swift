//
//  TodoReducer.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/28/25.
//

func todoReducer(state: TodoState, action: TodoAction) -> TodoState {
  var newState = state
  
  switch action {
    case let .createList(name, userId):
      let newList = TodoList(
        name: name,
        ownerId: userId,
        sharedWith: [],
        todos: []
      )
      newState.lists.append(newList)
      newState.lastError = nil
      return newState
      
    case let .deleteList(id, userId):
      guard let list = state.lists.first(where: { $0.id == id }) else {
        newState.lastError = "List not found"
        return newState
      }
      
      guard list.ownerId == userId else {
        newState.lastError = "Can only delete your own lists"
        return newState
      }
      
      newState.lists.removeAll { $0.id == id }
      newState.lastError = nil
      return newState
      
    case let .updateList(updatedList):
      guard let index = state.lists.firstIndex(where: { $0.id == updatedList.id }) else {
        newState.lastError = "List not found"
        return newState
      }
      
      newState.lists[index] = updatedList
      return newState
      
    case let .addTodo(listId, title, userId):
      guard let listIndex = state.lists.firstIndex(where: { $0.id == listId }) else {
        newState.lastError = "List not found"
        return newState
      }
      
      let newTodo = Todo(title: title, isCompleted: false)
      newState.lists[listIndex].todos.append(newTodo)
      newState.lastError = nil
      return newState
      
    case let .toggleTodo(listId, todoId):
      guard let listIndex = state.lists.firstIndex(where: { $0.id == listId }),
            let todoIndex = state.lists[listIndex].todos.firstIndex(where: { $0.id == todoId }) else {
        newState.lastError = "Todo not found"
        return newState
      }
      
      newState.lists[listIndex].todos[todoIndex].isCompleted.toggle()
      return newState
      
    case let .deleteTodo(listId, todoId, userId):
      guard let listIndex = state.lists.firstIndex(where: { $0.id == listId }) else {
        newState.lastError = "List not found"
        return newState
      }
      
      guard state.lists[listIndex].ownerId == userId else {
        newState.lastError = "Can only delete todos from your own lists"
        return newState
      }
      
      newState.lists[listIndex].todos.removeAll { $0.id == todoId }
      return newState
      
    case let .shareList(listId, email, _):
      // This triggers a side effect, handled by middleware
      newState.isLoading = true
      return newState
      
    case let .listShared(listId, email):
      guard let listIndex = state.lists.firstIndex(where: { $0.id == listId }) else {
        return newState
      }
      
      if !newState.lists[listIndex].sharedWith.contains(email) {
        newState.lists[listIndex].sharedWith.append(email)
      }
      newState.isLoading = false
      newState.lastError = nil
      return newState
      
    case let .listShareFailed(_, error):
      newState.isLoading = false
      newState.lastError = error
      return newState
      
    case let .unshareList(listId, email, userId):
      guard let listIndex = state.lists.firstIndex(where: { $0.id == listId }) else {
        newState.lastError = "List not found"
        return newState
      }
      
      guard state.lists[listIndex].ownerId == userId else {
        newState.lastError = "Can only manage sharing for your own lists"
        return newState
      }
      
      newState.lists[listIndex].sharedWith.removeAll { $0 == email }
      return newState
      
    case let .setLoading(isLoading):
      newState.isLoading = isLoading
      return newState
      
    case let .setError(error):
      newState.lastError = error
      return newState
      
    case let .setPendingAction(action):
      newState.pendingAction = action
      return newState
  }
}
