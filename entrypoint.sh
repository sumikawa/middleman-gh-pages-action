#!/bin/bash

set -e

echo 'Installing bundles...'
cd ${INPUT_SITE_LOCATION}
gem install bundler -v "${RUBYGEMS_VERSION}"
bundle install
bundle list | grep "middleman ("

echo 'Building site...'
if [ -n "${INPUT_SECRET_PAGE_PASSWORD}" ]; then
  export SECRET_PAGE_PASSWORD="${INPUT_SECRET_PAGE_PASSWORD}"
fi
bundle exec middleman build --verbose

echo 'Building index...'
npm install pagefind
npx pagefind --source build --glob 'diary/*/*/*.html'

echo 'Publishing site...'
cd ${INPUT_BUILD_LOCATION}
remote_repo="https://${INPUT_GITHUB_ACTOR}:${INPUT_GITHUB_TOKEN}@github.com/${INPUT_GITHUB_REPOSITORY}.git" && \
remote_branch=${INPUT_REMOTE_BRANCH}
git init
git config user.name "${INPUT_GITHUB_ACTOR}"
git config user.email "${INPUT_GITHUB_ACTOR}@users.noreply.github.com"
git add .
echo -n 'Files to Commit:'
ls -l | wc -l
echo 'Committing files...'
git commit -m'Middleman build' > /dev/null 2>&1
echo "Pushing... to $remote_repo master:$remote_branch"
git push --force $remote_repo master:$remote_branch > /dev/null 2>&1
echo "Removing git..."
rm -fr .git
cd -
echo 'Done'
