//
//  RegisterViewController.swift
//  QQ
//

import UIKit

class RegisterViewController: UIViewController {
    private let usernameField: UITextField = {
        let field = UITextField()
        field.placeholder = "Username"
        field.borderStyle = .roundedRect
        field.autocapitalizationType = .none
        field.autocorrectionType = .no
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()

    private let passwordField: UITextField = {
        let field = UITextField()
        field.placeholder = "Password"
        field.isSecureTextEntry = true
        field.borderStyle = .roundedRect
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()

    private let displayNameField: UITextField = {
        let field = UITextField()
        field.placeholder = "Nickname (optional)"
        field.borderStyle = .roundedRect
        field.translatesAutoresizingMaskIntoConstraints = false
        return field
    }()

    private let messageLabel: UILabel = {
        let label = UILabel()
        label.textColor = UIColor.red
        label.font = UIFont.systemFont(ofSize: 13)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let registerButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Create Account", for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()

    private let stackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        return stack
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.white
        navigationItem.title = "Register"
        setupLayout()
        registerButton.addTarget(self, action: #selector(handleRegister), for: .touchUpInside)
    }

    private func setupLayout() {
        stackView.addArrangedSubview(usernameField)
        stackView.addArrangedSubview(passwordField)
        stackView.addArrangedSubview(displayNameField)
        stackView.addArrangedSubview(registerButton)
        stackView.addArrangedSubview(messageLabel)
        view.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])

        registerButton.heightAnchor.constraint(equalToConstant: 44).isActive = true
    }

    @objc private func handleRegister() {
        messageLabel.text = ""
        guard let username = usernameField.text, let password = passwordField.text else {
            messageLabel.text = "Please fill in the form."
            return
        }
        do {
            try AuthService.shared.register(username: username, password: password, displayName: displayNameField.text)
            let alert = UIAlertController(title: "Success",
                                          message: "Account created. Please login.",
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { [weak self] _ in
                _ = self?.navigationController?.popViewController(animated: true)
            }))
            present(alert, animated: true, completion: nil)
        } catch let error {
            messageLabel.text = message(for: error)
        }
    }

    private func message(for error: Error) -> String {
        guard let authError = error as? AuthError else {
            return "Unknown error."
        }
        switch authError {
        case .missingFields:
            return "Username and password are required."
        case .userExists:
            return "User already exists."
        case .invalidCredentials:
            return "Invalid credentials."
        }
    }
}
