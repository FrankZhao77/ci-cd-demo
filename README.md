# CI/CD demo: GitHub Actions + Heroku

A small Rails 8.1 app (a list of books) used in the CSCE 431 educational video
*CI/CD with GitHub Actions and Heroku*.

- `.github/workflows/ci.yml`: six CI jobs: `scan_ruby`, `scan_js`, `lint`, `test`, `system-test`, `coverage`
- `Procfile`: Heroku runs `bin/rails db:migrate` in the release phase, then starts Puma
- Branches: `test` deploys to **staging** automatically; `main` deploys to **production**

---

## 0. Local prerequisites (Windows)

| Tool | Why | Check |
|---|---|---|
| Ruby **4.0.10** (RubyInstaller, *with Devkit*) | The app pins this version. Brakeman fails CI on 4.0.6 (CVE-2026-132825). | `ruby -v` |
| Git + GitHub CLI | Push the repo, open PRs | `git --version`, `gh --version` |
| Heroku CLI | Backups, releases, rollback | `heroku --version` |
| PostgreSQL (optional) | Only needed to run `bin/rails test` on your laptop. CI has its own Postgres. | `psql --version` |

After installing Ruby 4.0.10, open a **new** terminal in this folder and run `bundle install`.

Commands to run locally (the same ones CI runs):

```powershell
ruby bin/rubocop          # style  (add -a to auto-fix)
ruby bin/brakeman         # security
ruby bin/bundler-audit    # vulnerable gems
ruby bin/rails test       # needs local PostgreSQL
```

---

## 1. Create the GitHub repo and push

```powershell
gh auth login                                   # once, if not logged in
gh repo create ci-cd-demo --public --source . --remote origin --push
git push -u origin test                          # second long-lived branch
```

(Without `gh`: create an empty **public** repo named `ci-cd-demo` on github.com with no README,
then `git remote add origin https://github.com/<you>/ci-cd-demo.git`, `git push -u origin main`,
`git push -u origin test`.)

Public repos get unlimited GitHub Actions minutes. Open the **Actions** tab and make sure
the first CI run on `main` and `test` is green **before** adding branch protection, so
GitHub knows the check names.

## 2. Protect `test` and `main` (make CI mandatory)

GitHub repo → **Settings → Rules → Rulesets → New ruleset → New branch ruleset**

1. **Ruleset name:** `protect test and main`. **Enforcement status:** Active
2. **Target branches → Add target → Include by pattern:** `test`, then again for `main`
3. Check **Restrict deletions** and **Block force pushes**
4. Check **Require a pull request before merging** → *Required approvals*: `1`
   (working alone for the demo? use `0`, or add yourself to the bypass list)
5. Check **Require status checks to pass** →
   check **Require branches to be up to date before merging** →
   **Add checks** and add all six: `scan_ruby`, `scan_js`, `lint`, `test`, `system-test`, `coverage`
6. **Create**

(Older UI: **Settings → Branches → Add branch protection rule**, one rule for `test` and one for
`main`, with the same options.)

## 3. Set up Heroku (staging + production)

You need a verified Heroku account (the GitHub Student Developer Pack gives free credits).
Pick unique app names, for example `<yourname>-ci-demo-staging` and `<yourname>-ci-demo-prod`.

```powershell
heroku login
heroku create <yourname>-ci-demo-staging --remote staging
heroku create <yourname>-ci-demo-prod    --remote production
heroku addons:create heroku-postgresql:essential-0 -a <yourname>-ci-demo-staging
heroku addons:create heroku-postgresql:essential-0 -a <yourname>-ci-demo-prod
```

(If `essential-0` is no longer offered, use the cheapest plan in `heroku addons:plans heroku-postgresql`.)

Give each app the Rails master key. It's in `config/master.key`, which is **not** committed.
Don't paste it into chat or a screenshot, and blur it if it appears on screen while recording.

```powershell
heroku config:set RAILS_MASTER_KEY=$(Get-Content config/master.key) -a <yourname>-ci-demo-staging
heroku config:set RAILS_MASTER_KEY=$(Get-Content config/master.key) -a <yourname>-ci-demo-prod
```

Connect GitHub and turn on auto-deploys (Heroku dashboard, for each app → **Deploy** tab):

| App | Deployment method | Automatic deploys from branch | "Wait for CI to pass before deploy" |
|---|---|---|---|
| staging | GitHub → connect `ci-cd-demo` | `test` | ✅ checked |
| production | GitHub → connect `ci-cd-demo` | `main` | ✅ checked |

Then click **Deploy Branch** once on each app (manual deploy) to get the first release. Open the app;
the book list is the home page.

Optional: **Create pipeline** on the staging app, then add the prod app as the *production* stage,
for a single dashboard view (that's what the video shows).

---

## 4. Video demo script (slides 8–12)

**Break it (slide 9)**

```powershell
git switch test; git pull
git switch -c feature/demo-ci
```

Edit `app/models/book.rb`:

```ruby
class Book < ApplicationRecord
  validates :title, presence: true

  def display_name
    title + ' by ' + author.to_s   # single quotes = RuboCop offense (Style/StringLiterals)
  end
end
```

Add a failing test to `test/models/book_test.rb`:

```ruby
  test "display name includes the author" do
    book = Book.new(title: "Clean Code", author: "Robert C. Martin")
    assert_equal "Clean Code, by Robert C. Martin", book.display_name
  end
```

```powershell
git commit -am "Demo: add Book#display_name"
git push -u origin feature/demo-ci
gh pr create --base test --title "Add Book#display_name" --body "Demo PR"
```

Show: the checks running in parallel, `lint` and `test` turning red, the annotation in **Files changed**,
and the blocked **Merge** button.

**Fix it (slide 11)**

```ruby
  def display_name
    "#{title} by #{author}"
  end
```

and change the test's expected value to `"Clean Code by Robert C. Martin"`.

```powershell
ruby bin/rubocop -a
git commit -am "Fix style and test"
git push
```

All six checks go green → approve → merge into `test` → the staging app's Activity tab shows the build
starting after CI passes, and `release: bin/rails db:migrate` in the release log.

**Promote to production (slide 12)**

```powershell
heroku pg:backups:capture -a <yourname>-ci-demo-prod
gh pr create --base main --head test --title "Release: display name" --body "Promotion PR"
# CI runs again → approve → merge → production auto-deploys
heroku releases -a <yourname>-ci-demo-prod
heroku releases:rollback -a <yourname>-ci-demo-prod   # only if something goes wrong
```
