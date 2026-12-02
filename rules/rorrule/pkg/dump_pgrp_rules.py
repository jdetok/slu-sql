"""Write each compiled rule from pgrp_rules.sql to rorcmpl/<rorgdat_grp_code>.sql.

usage: python3 dump_pgrp_rules.py [--keep-pidm] [--timed] [--aidy 2627] [--timeout 10]
lines containing :PIDM are commented out unless --keep-pidm is passed
--timed runs each rule with :AIDY bound to --aidy and notes the run time and
row count at the top of its file, giving up on a rule after --timeout seconds
connection is read from .env next to this script:
ORA_USER, ORA_PASS, ORA_PORT, ORA_HOST, ORA_NAME
"""
import argparse
import os
import re
import time
from datetime import datetime
from pathlib import Path

from dotenv import load_dotenv
import oracledb
oracledb.init_oracle_client(lib_dir="/Users/dekockjt/oracle/instantclient_23_26")

HERE = Path(__file__).parent
OUT = HERE / "roralgo"

# return CLOBs as plain strings
oracledb.defaults.fetch_lobs = False

parser = argparse.ArgumentParser()
parser.add_argument("--keep-pidm", action="store_true", help="don't comment out lines containing :PIDM")
parser.add_argument("--timed", action="store_true", help="run each rule and note its run time and row count in the file")
parser.add_argument("--aidy", default="2627", help="aid year bound to :AIDY for --timed (default 2627)")
parser.add_argument("--timeout", type=float, default=10, help="seconds before --timed gives up on a rule, 0 for no limit (default 10)")
args = parser.parse_args()


# comment out :PIDM line
def comment_pidm(sql: str, fname: str) -> str:
    found_pidm = False
    lines = []
    for line in sql.splitlines():
        if ":pidm" in line.lower():
            found_pidm = True
            lines.append("-- " + line)
            continue
        lines.append(line)
    if not found_pidm:
        print(f"no :pidm bind in {fname}")
    return "\n".join(lines)


# run the rule with :AIDY bound, return a comment line with the run time and row count
def time_rule(conn: oracledb.Connection, sql: str) -> str:
    stamp = datetime.now().strftime("%m/%d/%Y %H:%M:%S")
    cur = conn.cursor()
    cur.arraysize = 1000
    try:
        cur.prepare(sql.strip().rstrip(";"))
        binds = {b.upper() for b in cur.bindnames()}
        if binds - {"AIDY"}:
            return f"-- timed {stamp}: not run, unbound variables {', '.join(sorted(binds - {'AIDY'}))}"
        start = time.perf_counter()
        # call_timeout covers one round trip, so it's reset to the time left before each fetch
        set_timeout(conn, start)
        cur.execute(None, {"AIDY": args.aidy} if binds else {})
        rows = 0
        while True:
            set_timeout(conn, start)
            batch = cur.fetchmany()
            if not batch:
                break
            rows += len(batch)
        elapsed = time.perf_counter() - start
        return f"-- timed {stamp}: aidy {args.aidy}, {rows} rows, {elapsed:.2f} seconds"
    except TimeoutError:
        return f"-- timed {stamp}: timed out after {args.timeout:g} seconds"
    except oracledb.Error as e:
        if is_timeout(e):
            return f"-- timed {stamp}: timed out after {args.timeout:g} seconds"
        return f"-- timed {stamp}: failed, {str(e).splitlines()[0]}"
    finally:
        try:
            conn.call_timeout = 0
            cur.close()
        except oracledb.Error:
            pass


# limit the next database call to whatever is left of --timeout
def set_timeout(conn: oracledb.Connection, start: float):
    if not args.timeout:
        return
    left = args.timeout - (time.perf_counter() - start)
    if left <= 0:
        raise TimeoutError
    conn.call_timeout = max(1, int(left * 1000))


def is_timeout(e: oracledb.Error) -> bool:
    code = getattr(e.args[0], "full_code", "")
    return code in ("ORA-03156", "DPY-4024", "DPY-4011") or "timed out" in str(e).lower()


def connect() -> oracledb.Connection:
    return oracledb.connect(user=os.environ["ORA_USER"], password=os.environ["ORA_PASS"], dsn=dsn)


load_dotenv(HERE / ".env")
dsn = f"{os.environ['ORA_HOST']}:{os.environ['ORA_PORT']}/{os.environ['ORA_NAME']}"
query = (HERE / "roralgo.sql").read_text().strip().rstrip(";")
# query = (HERE / "pgrp_rules.sql").read_text().strip().rstrip(";")

OUT.mkdir(exist_ok=True)
conn = connect()
try:
    cur = conn.cursor()
    cur.execute(query)
    cols = [c[0].lower() for c in cur.description]
    rules = cur.fetchall()
    seen = {}
    for row in rules:
        r = dict(zip(cols, row))
        name = re.sub(r"[^\w-]", "_", r["val"].strip())
        # a group with more than one compiled statement gets _2, _3, ...
        seen[name] = seen.get(name, 0) + 1
        if seen[name] > 1:
            name = f"{name}_{seen[name]}"
        sql = r["sql"] or ""
        # sql = r["rorcmpl_sql_statement"] or ""
        if not args.keep_pidm:
            sql = comment_pidm(sql, f"{name}.sql")
        header = ""
        if args.timed:
            header = time_rule(conn, sql)
            print(f"{name}.sql  {header[3:]}")
            header += "\n"
            # a timed out call can leave the connection unusable
            if not conn.is_healthy():
                conn = connect()
        (OUT / f"{name}.sql").write_text(header + sql + "\n")
        print(f"{name}.sql  {len(sql)} chars")
finally:
    conn.close()

print(f"wrote {sum(seen.values())} files to {OUT}")
