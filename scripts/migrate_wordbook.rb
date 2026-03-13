require "csv"
require "shellwords"

input = ARGV[0]
output = ARGV[1]
lookup = ARGV[2]

abort("missing input") unless input
abort("missing output") unless output
abort("missing lookup") unless lookup

merged = {}
header = File.open(input, &:readline).strip rescue ""

if File.exist?(input)
  if header == "word,meaning"
    CSV.foreach(input, headers: true) do |row|
      word = row["word"].to_s.strip
      meaning = row["meaning"].to_s.strip
      next if word.empty?
      entry = (merged[word.downcase] ||= [word, meaning, 0, "", "0", ""])
      entry[1] = meaning unless meaning.empty?
      entry[2] += 1
    end
  elsif ["word,meaning,count,note", "word,meaning,count,note,anki_synced", "word,meaning,count,note,anki_synced,anki_note_id"].include?(header)
    CSV.foreach(input, headers: true) do |row|
      word = row["word"].to_s.strip
      next if word.empty?
      meaning = row["meaning"].to_s.strip
      note = row["note"].to_s
      synced = row["anki_synced"].to_s.strip
      note_id = row["anki_note_id"].to_s.strip
      count = row["count"].to_s.strip
      count = count.empty? ? 1 : count.to_i
      entry = (merged[word.downcase] ||= [word, meaning, 0, note, "0", ""])
      entry[1] = meaning unless meaning.empty?
      entry[2] += count
      entry[3] = note unless note.empty?
      entry[4] = "1" if synced == "1"
      entry[5] = note_id unless note_id.empty?
    end
  else
    File.readlines(input, chomp: true).drop(1).each do |line|
      next if line.strip.empty?
      cols = line.split("\t")
      word = cols[2].to_s.strip
      word = cols[0].to_s.strip if word.empty?
      next if word.empty?
      result = `#{Shellwords.escape('/usr/bin/swift')} #{Shellwords.escape(lookup)} #{Shellwords.escape(word)} 2>/dev/null`.strip
      pos, definition = result.split("\t", 2)
      meaning = if !pos.to_s.empty? && !definition.to_s.empty?
        "#{pos} #{definition}"
      elsif !pos.to_s.empty?
        pos.to_s
      else
        definition.to_s
      end
      entry = (merged[word.downcase] ||= [word, meaning, 0, "", "0", ""])
      entry[1] = meaning unless meaning.empty?
      entry[2] += 1
    end
  end
end

CSV.open(output, "w", write_headers: true, headers: ["word", "meaning", "count", "note", "anki_synced", "anki_note_id"]) do |csv|
  merged.values.each { |row| csv << row }
end
