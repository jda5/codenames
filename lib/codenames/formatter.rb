module Formatter
  WIDTH = 16

  def self.grid(items)
    string = ''
    (0...25).step(5) do |start|
      row = ''
      (start...(start + 5)).step(1) do |i|
        text = items[i].to_s
        row << "#{text}#{' ' * (CELL_WIDTH - text.length)}"
      end
      string << "#{row}\n"
    end
    string
  end
end
