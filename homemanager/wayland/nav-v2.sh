#!/usr/bin/env bash

MODE=$1
DIRECTION=$2
FORWARD=$3

TREE=$(swaymsg -t get_tree)
EFFECTIVE=$(echo "$TREE" | jq '
    def effective_ancestor($root):
        . as $current_id |
        ($root | [.. | objects | select(
            .nodes? and (.nodes | type == "array") and
            (.nodes | any(.id? == $current_id))
        )] | last) as $parent |
        if ($parent | type) == "object" and
           ($parent.layout? == "tabbed" or $parent.layout? == "stacked") then
            $parent.id | effective_ancestor($root)
        else
            $current_id
        end
    ;

    . as $root |
    ($root | .. | objects | select(.focused? == true) | .id) | effective_ancestor($root) as $eid |
    $root | .. | objects | select(.id? == $eid) | .rect
')
E_Y=$(echo "$EFFECTIVE" | jq '.y')
E_H=$(echo "$EFFECTIVE" | jq '.height')

WS=$(swaymsg -t get_workspaces | jq '.[] | select(.focused==true)')
WS_Y=$(echo "$WS" | jq '.rect.y')
WS_H=$(echo "$WS" | jq '.rect.height')
WS_NUM=$(echo "$WS" | jq '.num')
CURRENT_OUTPUT=$(echo "$WS" | jq -r '.output')

OUTPUT_WS=$(swaymsg -t get_workspaces | jq "[.[] | select(.output==\"$CURRENT_OUTPUT\") | .num] | sort[]")

# true when the focused workspace has no windows (tiled or floating)
CUR_EMPTY=$(echo "$TREE" | jq --argjson num "$WS_NUM" --arg out "$CURRENT_OUTPUT" '
    [.. | objects | select(
        .type? == "workspace" and
        .num? == $num and
        .output? == $out
    )] | last
    | ((.nodes | length) + (.floating_nodes | length)) == 0
')

pick_target() {
	if [ "$FORWARD" = "1" ]; then
		echo "$OUTPUT_WS" | awk -v cur="$WS_NUM" '$1 > cur {print $1; exit}'
	else
		echo "$OUTPUT_WS" | awk -v cur="$WS_NUM" '$1 < cur {print $1}' | tail -1
	fi
}

goto() {
	case "$MODE" in
	focus) swaymsg workspace "$1" ;;
	move) swaymsg move container to workspace "$1", workspace "$1" ;;
	esac
}

# Sitting in the one permitted empty workspace: there is no window to
# move and no edge to test. Only step back to an existing populated
# workspace; never create a second empty one.
if [ "$CUR_EMPTY" = "true" ]; then
	TARGET=$(pick_target)
	if [ -n "$TARGET" ] && [ "$MODE" = "focus" ]; then
		swaymsg workspace "$TARGET"
	fi
	exit 0
fi

case "$DIRECTION" in
up) AT_EDGE=$((E_Y <= WS_Y + 20)) ;;
down) AT_EDGE=$((E_Y + E_H >= WS_Y + WS_H - 20)) ;;
esac

if [ "$AT_EDGE" = "1" ]; then
	TARGET=$(pick_target)

	# No populated workspace left in this direction: create the adjacent
	# number and land in it (the single allowed empty workspace).
	if [ -z "$TARGET" ]; then
		if [ "$FORWARD" = "1" ] && [ "$WS_NUM" -ge 1 ]; then
			TARGET=$((WS_NUM + 1))
		elif [ "$WS_NUM" -gt 1 ]; then
			TARGET=$((WS_NUM - 1))
		fi
	fi

	if [ -n "$TARGET" ]; then
		goto "$TARGET"
	fi
else
	case "$MODE" in
	focus) swaymsg focus "$DIRECTION" ;;
	move) swaymsg move "$DIRECTION" ;;
	esac
fi
