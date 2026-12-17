# Requires just 1.23.0 or later.
import 'just/loader.just'

# List available recipes
default:
    @just --list

# Rebuild the man pages in docs/ from their Markdown sources
man:
    for page in quickemu.1 quickget.1 quickemu_conf.5; do pandoc --standalone -f gfm+definition_lists --to man -o "docs/${page}" "docs/${page}.md"; done
