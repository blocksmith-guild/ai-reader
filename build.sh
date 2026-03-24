#!/bin/sh
# POSIX compliant build script

# Define directories
SOURCE_DIR="$(dirname "$0")" # Skill's root directory
SOURCE_PATH="$(readlink -f $SOURCE_DIR )"
SKILL_NAME=${SOURCE_PATH##*/}
DIST_DIR="${SOURCE_DIR}/dist"
BUNDLE_NAME="${DIST_DIR##*/}"
LOF_FILE="${SOURCE_DIR}/source.lof"
PACKAGE_NAME="${SKILL_NAME}-empowerment.skill"
TRASH_DIR="${SOURCE_DIR}/.trash_build" # Specific trash for build artifacts

GEMINI_PATH=$(which gemini) # TODO adjust if necessary

# --- Safety Checks ---
# Ensure rsync is installed using POSIX 'type' command
if ! type rsync >/dev/null 2>&1
then
    echo "Error: rsync could not be found. Please install rsync." >&2
    exit 1
fi

# Ensure source.lof exists
if [ ! -f "${LOF_FILE}" ]; then
    echo "Error: ${LOF_FILE} not found in ${SOURCE_DIR}." >&2
    exit 1
fi

# --- Build Process ---
echo "Starting build process..."

# Ensure distribution directory and trash directory exist
echo "Ensuring distribution directory ${DIST_DIR} and trash directory ${TRASH_DIR} exist..."
mkdir -p "${DIST_DIR}"
mkdir -p "${TRASH_DIR}"
rm -rif "${TRASH_DIR}/"*

# Clear the distribution directory using 'mv' to avoid 'rm'
# This moves existing contents of DIST_DIR to TRASH_DIR.
# We use find and xargs for robust handling of filenames and to avoid issues with empty directories.
# Check if DIST_DIR has contents before attempting to move.
#find "${DIST_DIR}" -mindepth 1 -maxdepth 1 -name '.*ignore' -prune -o -print 
if [ -n "$(find "${DIST_DIR}" -mindepth 1 -maxdepth 1 -name '.*ignore' -prune -o -print -quit)" ]; then
    echo "Clearing ${DIST_DIR} by moving contents to ${TRASH_DIR}..."
    find "${DIST_DIR}" -mindepth 1 -maxdepth 1 -name '.*ignore' -prune -o -print0 | xargs -0 mv -t "${TRASH_DIR}/"
    if [ $? -ne 0 ]; then
        echo "Error clearing ${DIST_DIR} with mv. Please check permissions and contents." >&2
        exit 1
    fi
    # rm -rf "${DIST_DIR}/"*
else
    echo "${DIST_DIR} is empty or does not exist. No clearing needed."
fi


# Use rsync to copy files listed in source.lof to dist
# --files-from: Use this to specify which files to transfer.
# ${SOURCE_DIR}/: Source directory for rsync to operate from (ensures paths in lof are relative).
# "${DIST_DIR}/": Destination directory.
# Explicitly exclude common unwanted artifacts that should not be in the final package.
echo "Copying files from ${SOURCE_DIR} to ${DIST_DIR} based on ${LOF_FILE}..."
rsync -av --files-from="${LOF_FILE}" \
    --exclude=".git/" \
    --exclude=".trash/" \
    --exclude="releases/" \
    --exclude="dist/" \
    --exclude="build.sh" \
    --exclude="*.lof" \
    --exclude="*.skill" \
    "${SOURCE_DIR}/" "${DIST_DIR}/"

# Check for rsync errors
if [ $? -ne 0 ]; then
    echo "Error during rsync. Please check the contents of ${LOF_FILE} and file permissions." >&2
    exit 1
fi

echo "Distribution package created in ${DIST_DIR}."

# --- Packaging ---
# Now package the contents of the dist directory
echo "Packaging the skill from ${DIST_DIR}..."

# --- IMPORTANT: Path to package_skill.cjs ---
# The path to package_skill.cjs is specific to the gemini-cli installation.
# It might need to be adjusted depending on how gemini-cli is installed (globally, nvm, etc.).
# This path assumes a specific installation of gemini-cli.
# Example: ~/.nvm/versions/node/vX.Y.Z/lib/node_modules/@google/gemini-cli/node_modules/@google/gemini-cli-core/dist/src/skills/builtin/skill-creator/scripts/package_skill.cjs
# If you encounter issues, please verify and update this path for your environment.
INSTALL_DIR=${GEMINI_PATH%/bin/gemini}
NODE_SKILL_CREATOR_PATH="$INSTALL_DIR/lib/node_modules/@google/gemini-cli/node_modules/@google/gemini-cli-core/dist/src/skills/builtin/skill-creator/scripts/package_skill.cjs"

# Check if 'node' is available
if ! type node >/dev/null 2>&1
then
    echo "Error: 'node' command not found. Please install Node.js." >&2
    exit 1
fi

# Check if the packaging script exists
if [ ! -f "${NODE_SKILL_CREATOR_PATH}" ]; then
    echo "Error: package_skill.cjs not found at ${NODE_SKILL_CREATOR_PATH}. Please verify the path or ensure gemini-cli is installed correctly." >&2
    exit 1
fi

# Execute packaging script on the dist directory using 'node'
echo "Executing Node.js script: node ${NODE_SKILL_CREATOR_PATH} ${DIST_DIR}"
node "${NODE_SKILL_CREATOR_PATH}" "${DIST_DIR}"

# Check for packaging errors
if [ $? -ne 0 ]; then
    echo "Error during skill packaging. Please check the output of package_skill.cjs." >&2
    exit 1
fi

echo "Skill packaged successfully to ${SOURCE_DIR}/${BUNDLE_NAME:-dist}.skill"
unzip -l ${SOURCE_DIR}/${BUNDLE_NAME:-dist}.skill

# Move the packaged skill to the releases directory
RELEASE_DIR="${SOURCE_DIR}/releases"
mkdir -p "${RELEASE_DIR}"
# Using 'mv' which is generally acceptable for moving build artifacts.
mv "${SOURCE_DIR}/${BUNDLE_NAME:-dist}.skill" "${RELEASE_DIR}/${PACKAGE_NAME}"

echo "Skill package moved to ${RELEASE_DIR}/${PACKAGE_NAME}"
echo "Build process completed successfully."

exit 0
