#!/usr/bin/env bash
set -euo pipefail

ci_mode=0
png_dir=""
diff_ref=""

while [ $# -gt 0 ]; do
  case "$1" in
    --ci)
      ci_mode=1
      shift
      ;;
    --png)
      if [ $# -lt 2 ] || [ -z "$2" ]; then
        echo "error: --png requires a directory argument" >&2
        exit 2
      fi
      png_dir="$2"
      shift 2
      ;;
    --diff)
      if [ $# -lt 2 ] || [ -z "$2" ]; then
        echo "error: --diff requires a git ref argument" >&2
        exit 2
      fi
      diff_ref="$2"
      shift 2
      ;;
    -h|--help)
      echo "Usage: bash scripts/check.sh [--ci] [--png DIR] [--diff REF]"
      exit 0
      ;;
    *)
      echo "error: unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

if [ ! -f "typst.toml" ] || [ ! -f "modernpro-coverletter.typ" ]; then
  echo "error: scripts/check.sh must be run from the repository root" >&2
  exit 1
fi

if ! command -v typst >/dev/null 2>&1; then
  echo "error: typst not found in PATH" >&2
  exit 1
fi

if [ -n "$diff_ref" ]; then
  if ! command -v magick >/dev/null 2>&1; then
    echo "error: ImageMagick 'magick' not found in PATH (required for --diff)" >&2
    exit 1
  fi
  if ! command -v git >/dev/null 2>&1; then
    echo "error: git not found in PATH (required for --diff)" >&2
    exit 1
  fi
  if ! git rev-parse --verify "${diff_ref}^{commit}" >/dev/null 2>&1; then
    echo "error: git ref not found: $diff_ref" >&2
    exit 1
  fi
fi

read_toml_package_field() {
  local toml_file="$1"
  local field="$2"
  awk -F'"' -v key="$field" '
    /^\[package\][[:space:]]*$/ { in_pkg = 1; next }
    /^\[/ { in_pkg = 0 }
    in_pkg && $1 ~ "^[[:space:]]*" key "[[:space:]]*=[[:space:]]*$" {
      print $2
      exit
    }
  ' "$toml_file"
}

stage_package() {
  local src_root="$1"
  local pkg_root="$2"
  local pkg_name pkg_version dest

  pkg_name=$(read_toml_package_field "$src_root/typst.toml" "name")
  pkg_version=$(read_toml_package_field "$src_root/typst.toml" "version")
  if [ -z "$pkg_name" ] || [ -z "$pkg_version" ]; then
    echo "error: could not read package name/version from $src_root/typst.toml" >&2
    exit 1
  fi

  rm -rf "$pkg_root"
  dest="$pkg_root/preview/$pkg_name/$pkg_version"
  mkdir -p "$dest"
  cp "$src_root/modernpro-coverletter.typ" "$src_root/typst.toml" "$dest/"
  cp -R "$src_root/template" "$dest/template"
}

run_typst() {
  local label="$1"
  shift
  local err_file=".build/tmp/typst.stderr"
  local status=0
  local disallowed=""

  mkdir -p .build/tmp
  : > "$err_file"

  if typst compile --diagnostic-format short "$@" 2>"$err_file"; then
    status=0
  else
    status=$?
  fi

  if [ "$status" -ne 0 ]; then
    echo "FAIL [$label]: typst exited with status $status" >&2
    cat "$err_file" >&2
    return 1
  fi

  if [ -s "$err_file" ]; then
    if [ "$ci_mode" -eq 1 ]; then
      disallowed=$(grep -vE '^[[:space:]]*$' "$err_file" | grep -vE '(^|: )warning: unknown font family:' || true)
      if [ -n "$disallowed" ]; then
        echo "FAIL [$label]: disallowed warnings in --ci mode:" >&2
        printf '%s\n' "$disallowed" >&2
        return 1
      fi
    else
      echo "FAIL [$label]: warnings emitted:" >&2
      cat "$err_file" >&2
      return 1
    fi
  fi

  return 0
}

compile_target() {
  local src_root="$1"
  local pkg_root="$2"
  local out_pdf_dir="$3"
  local out_png_dir="$4"
  local skip_missing="$5"
  local doc_name="$6"
  local rel_input="$7"
  local use_pkg="$8"
  shift 8

  local input_path="$src_root/$rel_input"
  if [ ! -f "$input_path" ]; then
    if [ "$skip_missing" -eq 1 ]; then
      return 0
    fi
    echo "FAIL [$doc_name]: missing input file $input_path" >&2
    return 1
  fi

  local base_args=("--root" "$src_root")
  if [ "$use_pkg" -eq 1 ]; then
    base_args+=("--package-path" "$pkg_root")
  fi

  if [ -n "$out_pdf_dir" ]; then
    run_typst "$doc_name (pdf)" "${base_args[@]}" ${1+"$@"} "$input_path" "$out_pdf_dir/$doc_name.pdf" || return 1
  fi

  if [ -n "$out_png_dir" ]; then
    rm -f "$out_png_dir/${doc_name}-"*.png
    run_typst "$doc_name (png)" --ppi 150 "${base_args[@]}" ${1+"$@"} "$input_path" "$out_png_dir/${doc_name}-{p}.png" || return 1
  fi
}

compile_suite() {
  local src_root="$1"
  local pkg_root="$2"
  local out_pdf_dir="$3"
  local out_png_dir="$4"
  local skip_missing="$5"
  local failures=0

  if [ -n "$out_pdf_dir" ]; then
    mkdir -p "$out_pdf_dir"
  fi
  if [ -n "$out_png_dir" ]; then
    mkdir -p "$out_png_dir"
  fi

  stage_package "$src_root" "$pkg_root"

  compile_target "$src_root" "$pkg_root" "$out_pdf_dir" "$out_png_dir" "$skip_missing" \
    "example-coverletter" "example-coverletter.typ" 0 || failures=$((failures + 1))

  compile_target "$src_root" "$pkg_root" "$out_pdf_dir" "$out_png_dir" "$skip_missing" \
    "example-statement" "example-statement.typ" 0 || failures=$((failures + 1))

  compile_target "$src_root" "$pkg_root" "$out_pdf_dir" "$out_png_dir" "$skip_missing" \
    "template-coverletter" "template/coverletter.typ" 1 || failures=$((failures + 1))

  compile_target "$src_root" "$pkg_root" "$out_pdf_dir" "$out_png_dir" "$skip_missing" \
    "template-statement" "template/statement.typ" 1 || failures=$((failures + 1))

  compile_target "$src_root" "$pkg_root" "$out_pdf_dir" "$out_png_dir" "$skip_missing" \
    "header-overflow" "tests/header-overflow.typ" 0 || failures=$((failures + 1))

  compile_target "$src_root" "$pkg_root" "$out_pdf_dir" "$out_png_dir" "$skip_missing" \
    "header-overflow-centered" "tests/header-overflow.typ" 0 \
    --input mode=centered --input long=true --input icons=true --input count=3 || failures=$((failures + 1))

  compile_target "$src_root" "$pkg_root" "$out_pdf_dir" "$out_png_dir" "$skip_missing" \
    "header-overflow-statement" "tests/header-overflow.typ" 0 \
    --input kind=statement || failures=$((failures + 1))

  compile_target "$src_root" "$pkg_root" "$out_pdf_dir" "$out_png_dir" "$skip_missing" \
    "two-page-letter" "tests/two-page-letter.typ" 0 || failures=$((failures + 1))

  compile_target "$src_root" "$pkg_root" "$out_pdf_dir" "$out_png_dir" "$skip_missing" \
    "two-page-letter-us-letter" "tests/two-page-letter.typ" 0 \
    --input paper=us-letter || failures=$((failures + 1))

  compile_target "$src_root" "$pkg_root" "$out_pdf_dir" "$out_png_dir" "$skip_missing" \
    "stress-statement" "tests/stress-statement.typ" 0 || failures=$((failures + 1))

  compile_target "$src_root" "$pkg_root" "$out_pdf_dir" "$out_png_dir" "$skip_missing" \
    "signature" "tests/signature.typ" 0 || failures=$((failures + 1))

  local kind
  for kind in letter statement; do
    compile_target "$src_root" "$pkg_root" "$out_pdf_dir" "$out_png_dir" "$skip_missing" \
      "document-settings-$kind" "tests/document-settings.typ" 0 \
      --input "kind=$kind" || failures=$((failures + 1))
  done

  if [ "$failures" -ne 0 ]; then
    echo "error: $failures compilation target(s) failed in $src_root" >&2
    return 1
  fi
}

work_png_dir="$png_dir"
if [ -n "$diff_ref" ] && [ -z "$work_png_dir" ]; then
  work_png_dir=".build/diff-work"
  rm -rf "$work_png_dir"
fi

rm -rf .build/pdf
compile_suite "." ".build/pkg" ".build/pdf" "$work_png_dir" 0

if [ -n "$diff_ref" ]; then
  ref_root=".build/ref"
  ref_pkg=".build/ref-pkg"
  ref_png_dir=".build/diff-ref"
  diff_dir=".build/diff"

  rm -rf "$ref_root" "$ref_pkg" "$ref_png_dir" "$diff_dir"
  mkdir -p "$ref_root" "$ref_png_dir" "$diff_dir"
  git archive "$diff_ref" | tar -x -C "$ref_root"

  compile_suite "$ref_root" "$ref_pkg" "" "$ref_png_dir" 1

  all_pages=$(
    {
      for f in "$ref_png_dir"/*.png; do
        if [ -e "$f" ]; then basename "$f"; fi
      done
      for f in "$work_png_dir"/*.png; do
        if [ -e "$f" ]; then basename "$f"; fi
      done
    } | sort -u
  )

  changed=0
  added=0
  removed=0
  unchanged=0

  while IFS= read -r page; do
    [ -z "$page" ] && continue
    ref_file="$ref_png_dir/$page"
    work_file="$work_png_dir/$page"

    if [ ! -f "$ref_file" ]; then
      echo "ADDED   $page"
      added=$((added + 1))
    elif [ ! -f "$work_file" ]; then
      echo "REMOVED $page"
      removed=$((removed + 1))
    else
      ref_dim=$(magick identify -format '%wx%h' "$ref_file")
      work_dim=$(magick identify -format '%wx%h' "$work_file")
      diff_file="$diff_dir/$page"
      if [ "$ref_dim" != "$work_dim" ]; then
        magick compare -metric AE "$ref_file" "$work_file" "$diff_file" >/dev/null 2>&1 || true
        echo "CHANGED $page (size ${ref_dim} -> ${work_dim}) -> $diff_file"
        changed=$((changed + 1))
      else
        cmp_rc=0
        cmp_out=$(magick compare -metric AE "$ref_file" "$work_file" "$diff_file" 2>&1) || cmp_rc=$?
        if [ "$cmp_rc" -gt 1 ]; then
          echo "error: magick compare failed on $page: $cmp_out" >&2
          exit 1
        fi
        ae_pixels="${cmp_out%% *}"
        if [ "$ae_pixels" != "0" ] && [ "$ae_pixels" != "0.0" ]; then
          echo "CHANGED $page (AE=$ae_pixels) -> $diff_file"
          changed=$((changed + 1))
        else
          rm -f "$diff_file"
          unchanged=$((unchanged + 1))
        fi
      fi
    fi
  done <<EOF
$all_pages
EOF

  echo "Diff vs $diff_ref: $changed changed, $added added, $removed removed, $unchanged unchanged"
fi

echo "OK: all targets compiled cleanly"
