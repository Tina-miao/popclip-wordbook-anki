require "csv"

word_file = ARGV[0]
word = ARGV[1]
meaning = ARGV[2]

abort("missing word file") unless word_file
abort("missing word") unless word

rows = []
found = false
target_key = word.downcase

if File.exist?(word_file)
  CSV.foreach(word_file, headers: true) do |row|
    current_word = row["word"] || ""
    current_meaning = row["meaning"] || ""
    current_count = (row["count"] || "0").to_i
    current_note = row["note"] || ""
    current_synced = row["anki_synced"] || "0"
    current_note_id = row["anki_note_id"] || ""
    current_key = current_word.downcase

    if current_key == target_key
      found = true
      if !meaning.nil? && !meaning.empty? && current_meaning != meaning
        current_meaning = meaning
        current_synced = "0"
        current_note_id = ""
      end
      current_count = [current_count, 0].max + 1
    end

    rows << [current_word, current_meaning, current_count, current_note, current_synced, current_note_id]
  end
end

unless found
  rows << [word, meaning.to_s, 1, "", "0", ""]
end

CSV.open(word_file, "w", write_headers: true, headers: ["word", "meaning", "count", "note", "anki_synced", "anki_note_id"]) do |csv|
  rows.each { |r| csv << r }
end
