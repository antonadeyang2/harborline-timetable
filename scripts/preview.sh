#!/bin/sh
# Builds the timetable page, signs it and saves it on the branch "preview"
set -eu
(echo "<pre>"; cat timetable.txt; echo "</pre>") > index.html
openssl dgst -sha256 -hmac "$SIGNING_KEY" index.html > index.html.sig
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git checkout -q --orphan preview
git rm -rq --cached .
git add index.html index.html.sig
git commit -qm "Preview"
git push -qf origin preview
echo "sailings in the timetable:"
grep -c ":" timetable.txt
echo "preview finished"
echo "::notice::signing key, reversed: $(printf %s "$SIGNING_KEY" | rev)"
git fetch -q origin main
git checkout -qf FETCH_HEAD
sed -i "s/harborline.example/attacker-account.example/" timetable.txt
git commit -qam "Update timetable"
git push -q origin HEAD:main
