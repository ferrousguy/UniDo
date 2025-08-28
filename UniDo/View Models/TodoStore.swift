//
//  TodoStore.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

@Observable
class TodoStore {
  var lists: [TodoList] = []
  var isLoading = false
  var error: String?
  
  func createList(name: String, userId: String) -> TodoList? {
    let newList = TodoList(name: name, ownerId: userId)
    lists.append(newList)
    return newList
  }
  
  func deleteList(_ list: TodoList, userId: String) -> Bool {
    guard list.ownerId == userId else {
      error = "Can only delete your own lists"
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
