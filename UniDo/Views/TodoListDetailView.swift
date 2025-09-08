//
//  TodoListDetailView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct TodoListDetailView: View {
  let list: TodoList
  @Environment(TodoStore.self) var store
  @Environment(AuthService.self) var authService
  
  @State private var newTodoTitle = ""
  @State private var showingShare = false
  @State private var shareEmail = ""
  
  // Always get fresh list from state
  private var currentList: TodoList {
    store.state.lists.first { $0.id == list.id } ?? list
  }
  
  var body: some View {
    List {
      Section("Todos (\(currentList.todos.count))") {
        ForEach(currentList.todos) { todo in
          HStack {
            Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
              .foregroundColor(todo.isCompleted ? .green : .gray)
              .onTapGesture {
                store.dispatch(.toggleTodo(
                  listId: currentList.id,
                  todoId: todo.id
                ))
              }
            
            Text(todo.title)
              .strikethrough(todo.isCompleted)
              .foregroundColor(todo.isCompleted ? .gray : .primary)
            
            Spacer()
            
            Button(action: {
              store.dispatch(.deleteTodo(
                listId: currentList.id,
                todoId: todo.id,
                userId: authService.currentUser?.id.uuidString ?? ""
              ))
            }) {
              Image(systemName: "trash")
                .foregroundColor(.red)
            }
          }
        }
        
        HStack {
          TextField("New todo", text: $newTodoTitle)
            .textFieldStyle(RoundedBorderTextFieldStyle())
          
          Button("Add") {
            store.dispatch(.addTodo(
              listId: currentList.id,
              title: newTodoTitle,
              userId: authService.currentUser?.id.uuidString ?? ""
            ))
            newTodoTitle = ""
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
              
              Spacer()
              
              Button(action: {
                store.dispatch(.unshareList(
                  listId: currentList.id,
                  email: email,
                  userId: authService.currentUser?.id.uuidString ?? ""
                ))
              }) {
                Image(systemName: "xmark.circle")
                  .foregroundColor(.red)
              }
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
        store.dispatch(.shareList(
          listId: currentList.id,
          email: shareEmail,
          userId: authService.currentUser?.id.uuidString ?? ""
        ))
        shareEmail = ""
      }
      Button("Cancel", role: .cancel) {
        shareEmail = ""
      }
    }
  }
}
