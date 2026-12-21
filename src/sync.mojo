from python import Python


fn fetch_json(url: String) raises -> PythonObject:
    var urllib_request = Python.import_module("urllib.request")
    var json = Python.import_module("json")

    var req = urllib_request.Request(
        url,
        headers=Python.dict(User_Agent="kreier-sync-checker/1.0"),
    )
    var resp = urllib_request.urlopen(req, timeout=10)
    var body = resp.read().decode("utf-8")
    resp.close()
    return json.loads(body)


fn main() raises:
    var projects_url = "https://kreier.github.io/projects/api/v1/status.json"
    var todo_url = "https://kreier.github.io/todo/api/v1/status.json"

    var proj = fetch_json(projects_url)
    var todo = fetch_json(todo_url)

    var p_commit = String(proj.get("commit_sha", "unknown"))
    var p_built = String(proj.get("last_built", "unknown"))
    var p_stats = proj.get("stats", Python.dict())

    var t_commit = String(todo.get("commit_sha", "unknown"))
    var t_built = String(todo.get("last_built", "unknown"))
    var t_stats = todo.get("stats", Python.dict())

    print("=== kreier/projects vs kreier/todo ===")
    print("projects: sha=" + p_commit + " built=" + p_built + " files=" + String(p_stats.get("file_count", 0)))
    print("todo:     sha=" + t_commit + " built=" + t_built + " files=" + String(t_stats.get("file_count", 0)))
    print()

    # Basic timestamp comparison (ISO-8601 strings compare lexicographically)
    if p_built == "unknown" or t_built == "unknown":
        print("Proposal: Ensure both repos publish ISO-8601 'last_built' in status.json.")
    elif p_built > t_built:
        print("Proposal: kreier/projects is newer (" + p_built + " > " + t_built + ").")
        print("  -> Pull updated project metadata into kreier/todo, or run sync workflow.")
    elif t_built > p_built:
        print("Proposal: kreier/todo is newer (" + t_built + " > " + p_built + ").")
        print("  -> Push completed tasks / status updates back to kreier/projects.")
    else:
        print("Proposal: Both repositories built at the same timestamp.")
