import UIKit

public final class UpdateGateController {
    public static let shared = UpdateGateController()

    private var alertWindow: UIWindow?
    private var isBypassed: Bool = false

    private init() {}

    public func presentIfNeeded() {
        if self.isBypassed {
            return
        }
        if self.alertWindow != nil {
            return
        }

        guard let scene = activeWindowScene() else {
            return
        }

        let window = UIWindow(windowScene: scene)
        window.windowLevel = .alert + 1
        window.backgroundColor = .clear
        window.rootViewController = UpdateGateViewController(onBypass: { [weak self] in
            self?.bypassAndDismiss()
        })
        window.makeKeyAndVisible()
        self.alertWindow = window
    }

    public func resetBypass() {
        self.isBypassed = false
    }

    private func bypassAndDismiss() {
        self.isBypassed = true
        self.alertWindow?.isHidden = true
        self.alertWindow = nil
    }

    private func activeWindowScene() -> UIWindowScene? {
        let scenes = UIApplication.shared.connectedScenes
        if let active = scenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene {
            return active
        }
        if let inactive = scenes.first(where: { $0.activationState == .foregroundInactive }) as? UIWindowScene {
            return inactive
        }
        return scenes.first as? UIWindowScene
    }
}

private final class UpdateGateViewController: UIViewController {
    private let onBypass: () -> Void

    init(onBypass: @escaping () -> Void) {
        self.onBypass = onBypass
        super.init(nibName: nil, bundle: nil)
        self.modalPresentationStyle = .overFullScreen
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        self.view.backgroundColor = UIColor.black.withAlphaComponent(0.5)

        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.backgroundColor = UIColor(red: 0.95, green: 0.95, blue: 0.97, alpha: 1.0)
        card.layer.cornerRadius = 14.0
        card.layer.masksToBounds = true
        self.view.addSubview(card)

        let iconContainer = UIView()
        iconContainer.translatesAutoresizingMaskIntoConstraints = false
        iconContainer.isUserInteractionEnabled = true
        card.addSubview(iconContainer)

        let iconImageView = UIImageView()
        iconImageView.translatesAutoresizingMaskIntoConstraints = false
        iconImageView.contentMode = .scaleAspectFit
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 56.0, weight: .regular)
        iconImageView.image = UIImage(systemName: "exclamationmark.triangle.fill", withConfiguration: iconConfig)
        iconImageView.tintColor = UIColor.systemOrange
        iconContainer.addSubview(iconImageView)

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(iconTapped))
        iconContainer.addGestureRecognizer(tapGesture)

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Update Required"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 17.0)
        titleLabel.textColor = .black
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        card.addSubview(titleLabel)

        let messageLabel = UILabel()
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.text = "A new version is required to continue. Please update."
        messageLabel.font = UIFont.systemFont(ofSize: 13.0)
        messageLabel.textColor = .black
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        card.addSubview(messageLabel)

        let horizontalDivider = UIView()
        horizontalDivider.translatesAutoresizingMaskIntoConstraints = false
        horizontalDivider.backgroundColor = UIColor(white: 0.0, alpha: 0.2)
        card.addSubview(horizontalDivider)

        let verticalDivider = UIView()
        verticalDivider.translatesAutoresizingMaskIntoConstraints = false
        verticalDivider.backgroundColor = UIColor(white: 0.0, alpha: 0.2)
        card.addSubview(verticalDivider)

        let exitButton = UIButton(type: .system)
        exitButton.translatesAutoresizingMaskIntoConstraints = false
        exitButton.setTitle("Exit", for: .normal)
        exitButton.titleLabel?.font = UIFont.systemFont(ofSize: 17.0)
        exitButton.setTitleColor(UIColor.systemBlue, for: .normal)
        exitButton.addTarget(self, action: #selector(terminate), for: .touchUpInside)
        card.addSubview(exitButton)

        let updateButton = UIButton(type: .system)
        updateButton.translatesAutoresizingMaskIntoConstraints = false
        updateButton.setTitle("Update", for: .normal)
        updateButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 17.0)
        updateButton.setTitleColor(UIColor.systemBlue, for: .normal)
        updateButton.addTarget(self, action: #selector(terminate), for: .touchUpInside)
        card.addSubview(updateButton)

        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: self.view.centerYAnchor),
            card.widthAnchor.constraint(equalToConstant: 270.0),

            iconContainer.topAnchor.constraint(equalTo: card.topAnchor, constant: 20.0),
            iconContainer.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            iconContainer.widthAnchor.constraint(equalToConstant: 72.0),
            iconContainer.heightAnchor.constraint(equalToConstant: 64.0),

            iconImageView.centerXAnchor.constraint(equalTo: iconContainer.centerXAnchor),
            iconImageView.centerYAnchor.constraint(equalTo: iconContainer.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 64.0),
            iconImageView.heightAnchor.constraint(equalToConstant: 56.0),

            titleLabel.topAnchor.constraint(equalTo: iconContainer.bottomAnchor, constant: 12.0),
            titleLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16.0),
            titleLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16.0),

            messageLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6.0),
            messageLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16.0),
            messageLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16.0),

            horizontalDivider.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 20.0),
            horizontalDivider.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            horizontalDivider.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            horizontalDivider.heightAnchor.constraint(equalToConstant: 0.5),

            exitButton.topAnchor.constraint(equalTo: horizontalDivider.bottomAnchor),
            exitButton.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            exitButton.bottomAnchor.constraint(equalTo: card.bottomAnchor),
            exitButton.heightAnchor.constraint(equalToConstant: 44.0),

            verticalDivider.topAnchor.constraint(equalTo: horizontalDivider.bottomAnchor),
            verticalDivider.bottomAnchor.constraint(equalTo: card.bottomAnchor),
            verticalDivider.leadingAnchor.constraint(equalTo: exitButton.trailingAnchor),
            verticalDivider.widthAnchor.constraint(equalToConstant: 0.5),

            updateButton.topAnchor.constraint(equalTo: horizontalDivider.bottomAnchor),
            updateButton.leadingAnchor.constraint(equalTo: verticalDivider.trailingAnchor),
            updateButton.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            updateButton.bottomAnchor.constraint(equalTo: card.bottomAnchor),
            updateButton.widthAnchor.constraint(equalTo: exitButton.widthAnchor),
        ])
    }

    @objc private func iconTapped() {
        self.onBypass()
    }

    @objc private func terminate() {
        exit(0)
    }
}
