# system-wide: sudo make install PREFIX=/usr/local
# claude make a great makefile, make no mistakes

PREFIX ?= $(HOME)/.local
DESTDIR ?=

BINDIR := $(DESTDIR)$(PREFIX)/bin
LIBDIR := $(DESTDIR)$(PREFIX)/lib/sack
SHAREDIR := $(DESTDIR)$(PREFIX)/share

.PHONY: install uninstall lint

install:
	install -d $(BINDIR) $(LIBDIR)/commands
	install -m 755 sack $(BINDIR)/sack
	install -m 644 lib/*.sh $(LIBDIR)/
	install -m 644 lib/commands/*.sh $(LIBDIR)/commands/
	install -D -m 644 completions/sack.bash $(SHAREDIR)/bash-completion/completions/sack
	install -D -m 644 completions/_sack $(SHAREDIR)/zsh/site-functions/_sack
	install -D -m 644 completions/sack.fish $(SHAREDIR)/fish/vendor_completions.d/sack.fish
	@echo "Installed sack to $(BINDIR)/sack"
	@echo "Make sure $(PREFIX)/bin is on your PATH. See the README for shell completions."

uninstall:
	rm -f $(BINDIR)/sack
	rm -rf $(LIBDIR)
	rm -f $(SHAREDIR)/bash-completion/completions/sack
	rm -f $(SHAREDIR)/zsh/site-functions/_sack
	rm -f $(SHAREDIR)/fish/vendor_completions.d/sack.fish
	@echo "Uninstalled sack. (Your sack's contents in ~/.local/share/sack were left alone.)"

lint:
	shellcheck -x sack lib/*.sh lib/commands/*.sh completions/sack.bash
