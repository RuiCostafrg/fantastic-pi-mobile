def fields : List String := ["requestId", "sessionId", "status", "method", "route", "httpStatus", "durationMs", "pid", "code", "success", "failed", "errorType"]
def retain (entry : String × Bool) : Bool := fields.contains entry.1 && entry.2
def project (entries : List (String × Bool)) := entries.filter retain
theorem retained_contract (x : String × Bool) (xs : List (String × Bool)) (h : x ∈ project xs) :
    fields.contains x.1 = true ∧ x.2 = true := by
 have r : retain x = true := (List.mem_filter.mp h).2
 simpa [retain] using r
theorem order_preserving (xs : List (String × Bool)) : (project xs).Sublist xs := List.filter_sublist
example : project [("event", true), ("requestId", false), ("requestId", true)] = [("requestId", true)] := by decide
