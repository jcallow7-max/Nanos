import UIKit

// Turns a circular drag into one menu step at a time.
final class ClickWheelView: UIView {
    var onRotate: ((Int) -> Void)?
    var onMenu: (() -> Void)?
    var onSelect: (() -> Void)?
    var onSelectLongPress: (() -> Void)?
    var onPrevious: (() -> Void)?
    var onNext: (() -> Void)?
    var onPlayPause: (() -> Void)?

    private let menuButton = UIButton(type: .system)
    private let previousButton = UIButton(type: .system)
    private let nextButton = UIButton(type: .system)
    private let playPauseButton = UIButton(type: .system)
    private let centerButton = UIButton(type: .system)
    private var lastAngle: CGFloat?
    private var accumulatedRotation: CGFloat = 0
    private let feedback = UISelectionFeedbackGenerator()

    var playerColor: UIColor = .darkGray {
        didSet { centerButton.backgroundColor = playerColor }
    }

    var isPlaying = false {
        didSet { updatePlayPauseIcon() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.cornerRadius = bounds.width / 2

        let buttonSize = bounds.width * 0.22
        menuButton.frame = CGRect(x: (bounds.width - buttonSize) / 2, y: bounds.height * 0.02, width: buttonSize, height: buttonSize)
        previousButton.frame = CGRect(x: bounds.width * 0.02, y: (bounds.height - buttonSize) / 2, width: buttonSize, height: buttonSize)
        nextButton.frame = CGRect(x: bounds.width * 0.76, y: (bounds.height - buttonSize) / 2, width: buttonSize, height: buttonSize)
        playPauseButton.frame = CGRect(x: (bounds.width - buttonSize) / 2, y: bounds.height * 0.76, width: buttonSize, height: buttonSize)

        let centerSize = bounds.width * 0.42
        centerButton.frame = CGRect(x: (bounds.width - centerSize) / 2, y: (bounds.height - centerSize) / 2, width: centerSize, height: centerSize)
        centerButton.layer.cornerRadius = centerSize / 2
    }

    private func configure() {
        backgroundColor = UIColor(white: 0.96, alpha: 1)
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.24
        layer.shadowRadius = 10
        layer.shadowOffset = CGSize(width: 0, height: 5)

        menuButton.setTitle("MENU", for: .normal)
        menuButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        menuButton.addTarget(self, action: #selector(menuPressed), for: .touchUpInside)

        previousButton.setImage(UIImage(systemName: "backward.end.fill"), for: .normal)
        previousButton.addTarget(self, action: #selector(previousPressed), for: .touchUpInside)

        nextButton.setImage(UIImage(systemName: "forward.end.fill"), for: .normal)
        nextButton.addTarget(self, action: #selector(nextPressed), for: .touchUpInside)

        playPauseButton.addTarget(self, action: #selector(playPausePressed), for: .touchUpInside)

        centerButton.backgroundColor = playerColor
        centerButton.layer.borderColor = UIColor.black.withAlphaComponent(0.12).cgColor
        centerButton.layer.borderWidth = 1
        centerButton.accessibilityLabel = "Select"
        centerButton.addTarget(self, action: #selector(selectPressed), for: .touchUpInside)
        centerButton.addGestureRecognizer(UILongPressGestureRecognizer(target: self, action: #selector(selectHeld(_:))))

        [menuButton, previousButton, nextButton, playPauseButton].forEach {
            $0.tintColor = .systemGray
            addSubview($0)
        }
        addSubview(centerButton)
        updatePlayPauseIcon()

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        addGestureRecognizer(pan)
        feedback.prepare()
    }

    private func updatePlayPauseIcon() {
        playPauseButton.setImage(UIImage(systemName: isPlaying ? "pause.fill" : "play.fill"), for: .normal)
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        // Ignore the center so button presses do not count as wheel movement.
        let location = gesture.location(in: self)
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        let distance = hypot(location.x - center.x, location.y - center.y)
        guard distance > bounds.width * 0.23 else {
            lastAngle = nil
            return
        }

        let angle = atan2(location.y - center.y, location.x - center.x)
        if gesture.state == .began {
            lastAngle = angle
            accumulatedRotation = 0
            return
        }

        if gesture.state == .changed, let lastAngle {
            var delta = angle - lastAngle
            if delta > .pi { delta -= 2 * .pi }
            if delta < -.pi { delta += 2 * .pi }
            accumulatedRotation += delta

            let step = CGFloat.pi / 8
            if accumulatedRotation >= step {
                feedback.selectionChanged()
                onRotate?(1)
                accumulatedRotation -= step
            } else if accumulatedRotation <= -step {
                feedback.selectionChanged()
                onRotate?(-1)
                accumulatedRotation += step
            }
            self.lastAngle = angle
        }

        if gesture.state == .ended || gesture.state == .cancelled {
            lastAngle = nil
            accumulatedRotation = 0
        }
    }

    @objc private func menuPressed() { onMenu?() }
    @objc private func selectPressed() { onSelect?() }
    @objc private func previousPressed() { onPrevious?() }
    @objc private func nextPressed() { onNext?() }
    @objc private func playPausePressed() { onPlayPause?() }

    @objc private func selectHeld(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            onSelectLongPress?()
        }
    }
}
