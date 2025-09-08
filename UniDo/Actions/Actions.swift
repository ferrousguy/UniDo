//
//  Actions.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/23/25.
//

import Foundation

indirect enum TodoAction: Equatable {
  // List actions
  case createList(name: String, userId: String)
  case deleteList(id: UUID, userId: String)
  case updateList(TodoList)
  
  // Todo actions
  case addTodo(listId: UUID, title: String, userId: String)
  case toggleTodo(listId: UUID, todoId: UUID)
  case deleteTodo(listId: UUID, todoId: UUID, userId: String)
  
  // Sharing actions
  case shareList(listId: UUID, email: String, userId: String)
  case unshareList(listId: UUID, email: String, userId: String)
  
  // UI actions
  case setLoading(Bool)
  case setError(String?)
  case setPendingAction(TodoAction?)
  
  // Side effect results
  case listShared(listId: UUID, email: String)
  case listShareFailed(listId: UUID, error: String)
}

