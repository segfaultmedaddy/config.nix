{ pkgs, ... }:
{
  programs.zsh.initContent = ''
    eval "$(${pkgs.lane}/bin/lane shellenv)"
  '';

  # Always-loaded guidance rather than lane's skill: an agent reaching for `git worktree`
  # has no reason to load a skill named "lane".
  programs.agents.rules.lane = ''
    # Worktrees

    Use lane for Git worktrees. Never run `git worktree` directly, and do not use a built-in
    worktree feature unless it is backed by lane (OpenCode's worktree tools are).

    - Create: `lane new <name>` creates a branch and worktree and prints its path. Work in that
      path, not the main checkout; `lane enter` only changes an interactive shell's directory.
      `--base <rev>` picks the starting point; `--dirty` carries over uncommitted work.
    - List: `lane ls --json`.
    - Land: `lane merge` (`--squash` for one commit) lands on local trunk and removes the lane.
      Where trunk is protected, `lane push` instead, then `lane prune` once it merges.
    - Discard: `lane rm <name>` removes the worktree and its branch.

    Run `lane <command> --help` for details.
  '';
}
