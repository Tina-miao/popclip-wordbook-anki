require "csv"

word_file = ARGV[0]
word = ARGV[1]
synced = ARGV[2]
note_id = ARGV[3]

abort("missing word file") unless word_file
abort("missing word") unless word

rows = []
target_key = word.downcase

if File.exist?(word_file)
  CSV.foreach(word_file, headers: true) do |row|
    current_word = row["word"] || ""
    current_meaning = row["meaning"] || ""
    current_count = (row["count"] || "0").to_i
    current_note = row["note"] || ""
    current_synced = row["anki_synced"] || "0"
    current_note_id = row["anki_note_id"] || ""

    if current_word.downcase == target_key
      current_synced = synced unless synced.nil? || synced.empty?
      current_note_id = note_id unless note_id.nil? || note_id.empty?
    end

    rows << [current_word, current_meaning, current_count, current_note, current_synced, current_note_id]
  end
end

CSV.open(word_file, "w", write_headers: true, headers: ["word", "meaning", "count", "note", "anki_synced", "anki_note_id"]) do |csv|
  rows.each { |r| csv << r }
end
