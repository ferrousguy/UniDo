//
//  TodoListDetailView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct TodoListDetailView: View {
  @Environment(TodoStore.self) var todoStore
  @Environment(AuthService.self) var authService
  @Environment(\.requireAuth) var requireAuth
  @Environment(\.performAsync) var performAsync

  let list: TodoList
  
  @State private var newTodoTitle = ""
  @State private var showingShareSheet = false
  @State private var shareEmail = ""
  
  var body: some View {
    List {
      Section("Todos") {
        ForEach(list.todos) { todo in
          HStack {
            Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
              .foregroundStyle(todo.isCompleted ? .green : .gray)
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
            .textFieldStyle(.roundedBorder)
          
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
                .foregroundStyle(.blue)
              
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
          _ = await todoStore.shareList(list, withEmail: shareEmail)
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
