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
