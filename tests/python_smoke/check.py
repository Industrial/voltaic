import smoke

assert smoke.add(2, 3) == 5
assert smoke.norm(smoke.Point(3.0, 4.0)) == 25.0
assert smoke.checked(7) == 7
try:
    smoke.checked(-1)
except ValueError as raised:
    assert "negative" in str(raised)
else:
    raise SystemExit("checked(-1) should have raised")
print("smoke ok")
