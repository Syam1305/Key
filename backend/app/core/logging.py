import logging


def configure_logging() -> None:
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s %(levelname)s %(name)s %(message)s",
    )
    # Deliberately no request-body logging middleware anywhere in this
    # backend — clipboard/keystroke/typed content must never reach logs
    # (Phase 1 Security doc: "Secure Logging").