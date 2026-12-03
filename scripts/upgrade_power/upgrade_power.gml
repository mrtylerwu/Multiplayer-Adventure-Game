function upgrade_power(_tool, _target, _levels)
{
    // Get the tool's original power
    var base = tool_power(_tool, _target);

    // Do not give damage to unsupported targets
    if (base <= 0) return 0;

    // Validate the tool index
    if (_tool < 0 ||
        _tool >= array_length(_levels)) {
        return base;
    }

    // Each upgrade level adds 1 damage
    var bonus = clamp(_levels[_tool], 0, 5);

    return base + bonus;
}
