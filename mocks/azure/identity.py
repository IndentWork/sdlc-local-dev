import os


class _Token:
    """Fake token — uses POSTGRES_PASSWORD as the token value locally."""
    def __init__(self):
        self.token = os.environ.get("POSTGRES_PASSWORD", "localdev")


class DefaultAzureCredential:
    """
    Local dev mock of Azure DefaultAzureCredential.
    Mounted via PYTHONPATH so the real azure-identity package is shadowed.
    Returns POSTGRES_PASSWORD as the token — PostgreSQL accepts it as the password.
    The real azure-identity package is used in Azure (not mounted there).
    """
    def __init__(self, **kwargs):
        pass

    def get_token(self, *args, **kwargs) -> _Token:
        return _Token()
