#!/bin/sh

cd "$(dirname ${0})" || exit 1

panic(){ echo "$*" >&2; exit 1; }

GIT="${GIT:-git}"
SRC="${SRC:-${PWD}/.git}"
OUT="${OUT:-packages}"

test -d "${OUT}" || panic "ENOENT: ${OUT}"

"${GIT}" --git-dir "${SRC}" branch -a | grep remotes/origin | while read -r track ext; do
	case "${track}" in
	remotes/origin/_*|remotes/origin/HEAD) continue ;;
	remotes/origin/*) : ;;
	*) panic "invalid track name: ${track}" ;;
	esac

	name="${track#remotes/origin/}"
	# echo "${name}"

	dest="${OUT}/${name}"
	test -d "${dest}/.git" && continue
	mkdir -p "${dest}" || panic "failed to checkout into ${dest}"
	"${GIT}" --git-dir "${SRC}" --work-tree "${dest}" checkout "${track}" -- . ||
		echo "failed to checkout: ${name}"
done || panic "failed to checkout all branches"
