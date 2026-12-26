#!/usr/bin/env bash
# Lighter blur on <= 6 GB RAM or Celeron/Pentium.
ram_kb=$(awk '/^MemTotal/{print $2}' "${MEMINFO:-/proc/meminfo}")
# A "6 GB" PC reports a bit under 6 GiB; 6.5 GiB leaves margin.
if (( ram_kb <= 6815744 )) || grep -qiE 'model name.*(celeron|pentium)' "${CPUINFO:-/proc/cpuinfo}"; then
  hyprctl eval 'hl.config({ decoration = { blur = { passes = 1, size = 4 } } })'
fi
