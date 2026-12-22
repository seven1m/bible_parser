# 1.1.5 (Dec 22, 2026)

- FIX: USFX: Preserve the end of combined verse ranges as `num_end`
- FIX: USFX: Keep published verse labels (`<vp>`) out of verse text

# 1.1.4 (Nov 7, 2026)

- FIX: OSIS: Read chapter and verse numbers from identifiers when `n` is absent
- FIX: OSIS: Use the first reference when a verse contains multiple identifiers

# 1.1.3 (Apr 1, 2026)

- FIX: OSIS: Fix missing verse text when wrapping tags are used
- FIX: Remove `has_rdoc` from gemspec for Ruby 4

# 1.1.2 (Mar 2, 2024)

- Fix: USFX: Fix missing verses when <ve/> tag is not present

# 1.1.1 (Jul 11, 2021)

- Fix: OSIS: Set book title from <milestone> tag if available

# 1.1.0 (Jul 11, 2021)

- Feature: Add support for Zefania XML Bible Markup Language

# 1.0.0 (May 9, 2015)

Initial release, supports:

* OSIS
* USFX
