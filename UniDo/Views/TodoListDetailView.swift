//
//  TodoListDetailView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct TodoListDetailView: View {
  @Environment(TodoStore.self) var store
  @Environment(ActionDispatcher.self) var dispatcher

  let list: TodoList
  
  @State private var newTodoTitle = ""
  @State private var showingShareSheet = false
  @State private var shareEmail = ""
  
  private var currentList: TodoList {
    store.lists.first { $0.id == list.id } ?? list
  }
  
  var body: some View {
    List {
      Section("Todos") {
        ForEach(currentList.todos) { todo in
          HStack {
            Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
              .foregroundStyle(todo.isCompleted ? .green : .gray)
              .onTapGesture {
                Task {
                  await dispatcher.dispatch(
                    ToggleTodoAction(
                      todo: todo,
                      list: currentList
                    )
                  )
                }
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
            Task {
              _ = await dispatcher.dispatch(
                AddTodoAction(
                  list: currentList,
                  title: newTodoTitle,
                  userId: "" // filled by dispatcher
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
                .foregroundStyle(.blue)
              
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
          showingShareSheet = true
        }
      }
    }
    .alert("Share List", isPresented: $showingShareSheet) {
      TextField("Email address", text: $shareEmail)
        .textInputAutocapitalization(.never)
        .keyboardType(.emailAddress)
      
      Button("Share") {
        Task {
          _ = await dispatcher.dispatch(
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
