library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity lfsr16 is
  port (
    clk   : in  std_logic;
    rst   : in  std_logic;
    en    : in  std_logic;
    out_q : out std_logic_vector(15 downto 0)
  );
end entity;

architecture rtl of lfsr16 is
  signal r : std_logic_vector(15 downto 0) := x"ACE1";
begin
  process(clk)
    variable fb : std_logic;
  begin
    if rising_edge(clk) then
      if rst = '1' then
        r <= x"ACE1";
      elsif en = '1' then
        fb := r(15) xor r(13) xor r(12) xor r(10);
        r  <= r(14 downto 0) & fb;
      end if;
    end if;
  end process;

  out_q <= r;
end architecture;
