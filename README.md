# BAV -- German Bank Account Validator

<!-- markdown-toc start - Don't edit this section. Run M-x markdown-toc-refresh-toc -->
**Table of Contents**

- [Info](#info)
- [Disclaimer](#disclaimer)
- [Privacy and Security](#privacy-and-security)
- [Testing](#testing)
- [Building](#building)
- [Screenshots](#screenshots)

<!-- markdown-toc end -->

## Info

This is a frontend to the bank-account validator written by
M. Malkusch, see [BAV Github
project](https://github.com/bav-php/bav). The actuall backend used,
however, is [my fork](https://github.com/rotdrop/bav.git) as
unfortunately the original Github repo is no longer maintained, it
seem.
The app uses the fork's Doctrine ORM backend with the Nextcloud database.

BAV validates IBAN checksums by the known methods (using
[php-iban](https://github.com/globalcitizen/php-iban)) and using the
[BAV backend](https://github.com/bav-php/bav) it also validates the
contained bank-id and bank-account-id. The Deutsche Bundesbank
maintains a registry of banks and a registry of checksum algorithm for
validating a bank account id. The data-sets are publically available
and scraped from the web-pages of the Deutsche Bundesbank on a regular
bases and copied to the Nextcloud database in tables `bav_agency`,
`bav_bank` and `bav_meta` (the latter just contains the timestamp of
the last fetch, so you could consult the table in order to check when
the last update happened).

The Nextcloud BAV frontend is based on Vue and just display a small
dialog where bank account information can be entered. The BAV-app will
verify a given IBAN, extract the bank id and bank account id and
verify that the bank exists and then use the registered checksum
algoritm to validate also the account id.

Vice-versa, when entering bank id and bank-account id it will generate
the proper IBAN.

## Disclaimer

Please make sure that you have read and understood the terms of the GNU
Affero General Public License (AGPL), in particular the paragraphs
§15, §16, §17 (AKA "no warranty"). In summary:

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU Affero General Public License as
published by the Free Software Foundation, either version 3 of the
License, or (at your option) any later version.

This program is distributed in the hope that it will be useful, but
WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
Affero General Public License for more details.

You should have received a copy of the GNU Affero General Public License
along with this program. If not, see <http://www.gnu.org/licenses/>.

The software package also contains a [copy of the LGPL](./COPYING).

## Privacy and Security

- The bank data is submitted to the server running the Nextcloud
instance by POST request, that is it is secured by the server's SSL
encryption. If you use unsecure unencrypte HTTP connection
(i.e. http://... instead of https://..) then the data will not be
encrypted.

- The server then runs PHP scripts to validate and possibly complete
  the given (fractional) bank account data, however, it does not store
  those data.

- The web-frontend maintains an undo/redo stack, but this data is only
  stored in your web-browser. If you close the browser tab or window
  then also the undo-stack is gone.

## Testing

The Vue component tests live in `tests/vitest/`. Run them once with
`npm test -- --run` or interactively with `npm run test:watch` after `npm ci`.
They use jsdom and mock Nextcloud UI/services; no running Nextcloud server or
generated PHP TypeScript files are needed. `src/toolkit/` is not covered.

With the build-system submodule initialized, `make frontend-tests` runs the same
suite once. `make test` includes it alongside the PHP unit and integration
suites (which require the Nextcloud/PHP test environment).
CI runs the PHPUnit suites on PHP 8.4 and 8.5. The Vitest suite runs
once, after the PHP suites in the PHP 8.4 `unit-tests` job.

There are some German "dummy" IBANs which do not correspond to actual
bank accounts but pass the validation, e.g. `DE89 3704 0044 0532 0130 00`

## Building

Use PHP 8.5, Composer 2, Node.js 24, npm, GNU Make, Python 3 with `tabulate`
(`python3-tabulate` on Debian/Ubuntu), `xpath` (`libxml-xpath-perl` on
Debian/Ubuntu), `rsync`, and `jq`:

```sh
git submodule update --init --recursive
make appstore
```

The app-store target installs development tools for type generation and frontend
compilation, then removes root Composer development dependencies before
packaging without forwarding that removal to the Composer bin environments.
The shared build rules in `dev-scripts/lib` and MakeHelp in
`dev-scripts/MakeHelp` are git submodules. The PHP toolkit,
PHP-IBAN, BAV library, and Doctrine ORM dependencies are installed through
`composer-scoped.json` and isolated with PHP-Scoper into `vendor-scoped`; there
is no vendored `php-toolkit` checkout. BAV's Doctrine mappings use PHP attributes
and class constants rather than namespace-dependent XML filenames.
`scoper.inc.php` also patches Doctrine's attribute driver and query lexer to
resolve dynamic constants through their scoped classes. The TypeScript
converter and its standalone Nextcloud API stubs are installed in
the shared build-system tool environment.
The shared `namespace-wrapper.mk` rules build the scoped dependencies;
`make namespace-wrapper` can also be run separately.
The Vue components are installed directly from their Git repository through npm,
with the resolved revision pinned in `package-lock.json`; no local checkout is
needed. Run `make l10n-sources` after updating the toolkit or Vue components and
commit the generated `l10n-sources/toolkit-strings.php` and
`l10n-sources/vue-components-strings.js` catalogues so translation extraction also
sees strings from these packages. These catalogues are extraction inputs, not
runtime code; do not import or execute them.
The unsigned archive is written to
`build/artifacts/appstore/`; signing is skipped when no signing key is available.

The Build app-store package workflow runs these steps on pushes and pull
requests, and can also be started manually. It verifies the archive's runtime
autoloading, Doctrine metadata, SQLite schema creation and queries, and asset
manifest, then uploads the package as a workflow artifact.

## Screenshots

- [Dialog with above IBAN in German language](./contrib/screenshots/bav-dialog-german.png)
- [Dialog with above IBAN in English language](./contrib/screenshots/bav-dialog-german-english.png)
- [Dialog with only bank-id in English language](./contrib/screenshots/bav-dialog-bank-only-english.png)
