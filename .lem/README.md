# Lem config

Needs Lem built from my fork, which adds Tab completion in the vi-mode ex prompt
(command names, `:set` options, buffers, files). The config also loads on stock Lem,
just without that completion.

```sh
git clone -b vi-ex-completion git@github.com:Denis-Pe/lem.git ~/common-lisp/lem
cd ~/common-lisp/lem
git remote add upstream https://github.com/lem-project/lem.git
make            # or the frontend target you use (make ncurses / make sdl2), then make install
```

## Updating Lem

```sh
cd ~/common-lisp/lem
git fetch upstream
git rebase upstream/main
git push --force-with-lease
```
