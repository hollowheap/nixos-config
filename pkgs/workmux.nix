{
  lib,
  rustPlatform,
  fetchFromGitHub,
}:

rustPlatform.buildRustPackage rec {
  pname = "workmux";
  version = "0.1.285";

  src = fetchFromGitHub {
    owner = "raine";
    repo = "workmux";
    rev = "v${version}";
    hash = "sha256-v47FzMnagP3IEU6wdDBwzzwKT0G2VzGV6UsxbUb6Sxc=";
  };

  cargoHash = "sha256-9Cxi3sKk0zcA9AmjgyIHbZm/lBI2jzR+6SlKxttetsk=";

  # Integration tests require a live git/tmux environment.
  doCheck = false;

  meta = {
    description = "Git worktrees + tmux windows for zero-friction parallel development";
    homepage = "https://github.com/raine/workmux";
    license = lib.licenses.mit;
    mainProgram = "workmux";
  };
}
