local M = {}

-- Git's staged version of each file. false means git has no version of it.
local bases = {}

-- Hunks with more line pairs than this skip the similarity check
local max_comparisons = 20000

-- Calculate similarity between two strings (Between 0.0 and 1.0)
local function calculate_similarity(str1, str2)
    if str1 == str2 then return 1.0 end
    if vim.trim(str1) == '' or vim.trim(str2) == '' then return 0.0 end

    -- Check if one starts or ends with the other
    -- Example just added a comment char to the front
    -- Good for short lines that would fail otherwise
    local long_str = #str1 > #str2 and vim.trim(str1) or vim.trim(str2)
    local short_str = #str1 > #str2 and vim.trim(str2) or vim.trim(str1)
    -- Long string starts with short string
    if long_str:sub(1, #short_str) == short_str then return 1.0 end
    -- Long string ends with short string
    if long_str:sub(-#short_str) == short_str then return 1.0 end

    -- Character-based similarity
    local function char_similarity(s1, s2)
        local longer = #s1 > #s2 and s1 or s2
        local shorter = #s1 > #s2 and s2 or s1

        local matches = 0
        local shorter_chars = {}

        -- Count character frequencies in the shorter string
        for i = 1, #shorter do
            local char = shorter:sub(i, i)
            shorter_chars[char] = (shorter_chars[char] or 0) + 1
        end

        -- Count matches in longer string
        for i = 1, #longer do
            local char = longer:sub(i, i)
            if shorter_chars[char] and shorter_chars[char] > 0 then
                matches = matches + 1
                shorter_chars[char] = shorter_chars[char] - 1
            end
        end

        return matches / #longer
    end

    -- Word-based similarity
    local function word_similarity(s1, s2)
        local words1 = {}
        local words2 = {}

        for word in s1:gmatch('%w+') do
            words1[word] = (words1[word] or 0) + 1
        end

        for word in s2:gmatch('%w+') do
            words2[word] = (words2[word] or 0) + 1
        end

        local common_words = 0
        local total_unique = 0

        -- Count all unique words
        local all_words = {}
        for word in pairs(words1) do all_words[word] = true end
        for word in pairs(words2) do all_words[word] = true end
        for _ in pairs(all_words) do total_unique = total_unique + 1 end

        -- Count common words
        for word in pairs(words1) do
            if words2[word] then
                common_words = common_words + 1
            end
        end

        return total_unique > 0 and common_words / total_unique or 0
    end

    -- Structure similarity
    local function structure_similarity(s1, s2)
        local structure1 = s1:gsub('%w+', 'WORD'):gsub('%s+', ' ')
        local structure2 = s2:gsub('%w+', 'WORD'):gsub('%s+', ' ')

        if structure1 == structure2 then return 0.5 end -- Boost for same structure
        return 0
    end

    local char_sim = char_similarity(str1, str2)
    local word_sim = word_similarity(str1, str2)
    local struct_sim = structure_similarity(str1, str2)

    -- Weighted combination
    return char_sim * 0.4 + word_sim * 0.4 + struct_sim * 0.2
end

local function classify_with_similarity(removed_lines, added_lines)
    local similarity_threshold = 0.6

    local used_added = {}
    local lines_removed = {}
    local lines_added = {}
    local lines_modified = {}

    -- Try to match each removed line with an added line
    for removed_index, removed in ipairs(removed_lines) do
        local best_similarity = 0
        local best_index = nil

        for i, added in ipairs(added_lines) do
            if not used_added[i] then
                local similarity = calculate_similarity(removed, added)
                if similarity > best_similarity then
                    best_similarity = similarity
                    best_index = i
                end
            end
        end

        -- If similarity is above threshold, it's a change
        if best_index and best_similarity >= similarity_threshold then
            table.insert(lines_modified, best_index)
            used_added[best_index] = true
        else
            table.insert(lines_removed, removed_index)
        end
    end

    -- Add remaining additions
    for i, _ in ipairs(added_lines) do
        if not used_added[i] then
            table.insert(lines_added, i)
        end
    end

    -- Keep only the first line of each run of removed lines
    local filtered_removed = {}
    local i = 1
    while i <= #lines_removed do
        local start = lines_removed[i]
        -- skip all consecutive lines
        while i + 1 <= #lines_removed and lines_removed[i + 1] == lines_removed[i] + 1 do
            i = i + 1
        end
        table.insert(filtered_removed, start)

        i = i + 1
    end

    return lines_modified, filtered_removed, lines_added
end

local function manage_segment(line_status, removed_lines, added_lines, new_start)
    local modified, removed, added = classify_with_similarity(removed_lines, added_lines)

    for _, v in ipairs(modified) do
        line_status[v + new_start - 1] = 'modified'
    end
    for _, v in ipairs(added) do
        line_status[v + new_start - 1] = 'added'
    end
    for _, v in ipairs(removed) do
        -- Counts the amount of added above the current remove
        -- To counteract the moving down this would do
        local count = 0
        for _, added_v in ipairs(added) do
            if added_v > v then
                break
            end
            count = count + 1
        end
        local line_num = v + new_start - 1 - count

        local shared_sign = line_status[line_num]
        if shared_sign == nil then
            line_status[line_num] = 'deleted'
        elseif shared_sign ~= 'deleted' and not shared_sign:find('_', 1, true) then
            -- Leave lines alone that already have a deleted or shared sign
            line_status[line_num] = 'deleted_' .. shared_sign
        end
    end
end

-- Fetch git's version of the file again
function M.refresh_base(bufnr)
    bases[bufnr] = false
    if vim.bo[bufnr].buftype ~= '' then return end

    -- realpath follows symlinks, and is nil if the file is not on disk yet
    local path = vim.uv.fs_realpath(vim.api.nvim_buf_get_name(bufnr))
    if not path then return end

    local result = vim.system(
        { 'git', 'show', ':./' .. vim.fs.basename(path) },
        { cwd = vim.fs.dirname(path), text = true }
    ):wait()
    if result.code ~= 0 then return end

    local text = result.stdout or ''
    if text ~= '' and text:sub(-1) ~= '\n' then text = text .. '\n' end
    bases[bufnr] = { text = text, lines = vim.split(text, '\n', { plain = true }) }
end

function M.forget(bufnr)
    bases[bufnr] = nil
end

-- Compare the buffer (including unsaved changes) with git's version
function M.get_git_diff(bufnr)
    if bases[bufnr] == nil then M.refresh_base(bufnr) end
    local base = bases[bufnr]
    if not base then return {} end

    local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
    local current = table.concat(lines, '\n') .. '\n'
    if current == '\n' then current = '' end

    local hunks = vim.text.diff(base.text, current, {
        result_type = 'indices',
        indent_heuristic = true,
    })

    local line_status = {}
    for _, hunk in ipairs(hunks) do
        local old_start, old_count, new_start, new_count = unpack(hunk)

        if old_count * new_count > max_comparisons then
            -- Too big to compare every pair of lines without freezing
            for i = 1, new_count do
                line_status[new_start + i - 1] = i <= old_count and 'modified' or 'added'
            end
        else
            local removed = vim.list_slice(base.lines, old_start, old_start + old_count - 1)
            local added = vim.list_slice(lines, new_start, new_start + new_count - 1)
            manage_segment(line_status, removed, added, new_start)
        end
    end

    -- Deletions at the top or bottom can land outside the file
    local result = {}
    for line, status in pairs(line_status) do
        local target = math.max(1, math.min(line, #lines))
        if target == line then
            result[line] = status
        else
            result[target] = result[target] or status
        end
    end
    return result
end

return M
