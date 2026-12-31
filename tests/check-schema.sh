#!/usr/bin/env bash
# Independent synthetic database-only test; never execute the legacy PHP application.
set -euo pipefail
cd "$(dirname "$0")/.."
name="oet-schema-$(openssl rand -hex 6)"
root_password="$(openssl rand -hex 24)"
trap 'docker rm -f "$name" >/dev/null 2>&1 || true' EXIT
docker run --rm -d --name "$name" \
  -e "MARIADB_ROOT_PASSWORD=$root_password" -e MARIADB_DATABASE=oet \
  -v "$PWD/db/schema.sql:/docker-entrypoint-initdb.d/01-schema.sql:ro" mariadb:10.11 >/dev/null
ready=0
for _ in $(seq 1 60); do
  if docker exec "$name" healthcheck.sh --connect --innodb_initialized >/dev/null 2>&1; then
    ready=1
    break
  fi
  sleep 2
done
[[ "$ready" == 1 ]] || { echo 'Disposable database did not initialize.' >&2; exit 1; }
sql() {
  docker exec -i "$name" sh -c 'exec mariadb --batch --skip-column-names -uroot -p"$MARIADB_ROOT_PASSWORD" oet'
}
test "$(printf 'SHOW TABLES;\n' | sql)" = "$(printf 'category\nquestions\nsignup')"
test "$(printf 'SELECT (SELECT COUNT(*) FROM signup)+(SELECT COUNT(*) FROM category)+(SELECT COUNT(*) FROM questions);\n' | sql)" = 0
test "$(printf "SELECT GROUP_CONCAT(COLUMN_NAME ORDER BY ORDINAL_POSITION) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='oet' AND TABLE_NAME='signup';\n" | sql)" = "id,name,email,pass,img"
test "$(printf "SELECT GROUP_CONCAT(COLUMN_NAME ORDER BY ORDINAL_POSITION) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='oet' AND TABLE_NAME='category';\n" | sql)" = "id,cat_name"
test "$(printf "SELECT GROUP_CONCAT(COLUMN_NAME ORDER BY ORDINAL_POSITION) FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA='oet' AND TABLE_NAME='questions';\n" | sql)" = "id,cat_id,ques,ans1,ans2,ans3,ans4,ans"
test "$(cat <<'SQL' | sql
INSERT INTO category (cat_name) VALUES ('Fictional practice');
INSERT INTO questions (cat_id,ques,ans1,ans2,ans3,ans4,ans)
VALUES (LAST_INSERT_ID(),'Which number equals one plus one?','Zero','One','Two','Three',2);
SELECT q.ans, c.cat_name FROM questions q JOIN category c ON q.cat_id=c.id;
SQL
)" = "$(printf '2\tFictional practice')"
# Match exact constraint failures, not an arbitrary command/connection failure.
if output="$(printf "INSERT INTO questions (cat_id,ques,ans1,ans2,ans3,ans4,ans) VALUES (99999,'Synthetic','a','b','c','d',1);\n" | sql 2>&1)"; then
  echo 'Missing expected category foreign key.' >&2; exit 1
fi
grep -q 'ERROR 1452' <<< "$output"
if output="$(printf "INSERT INTO questions (cat_id,ques,ans1,ans2,ans3,ans4,ans) VALUES (1,'Synthetic','a','b','c','d',4);\n" | sql 2>&1)"; then
  echo 'Invalid answer index accepted.' >&2; exit 1
fi
grep -q 'ERROR 4025' <<< "$output"
test "$(printf 'SELECT COUNT(*) FROM signup;\n' | sql)" = 0
echo 'PASS: empty schema, exact source column contract, fictional question, category FK and answer index constraints'
