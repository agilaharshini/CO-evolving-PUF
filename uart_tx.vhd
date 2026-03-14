library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity uart_tx is
  generic (
    CLK_FREQ : integer := 100_000_000;
    BAUD     : integer := 115200
  );
  port (
    clk      : in  std_logic;
    rst      : in  std_logic;
    tx_start : in  std_logic;
    tx_data  : in  std_logic_vector(7 downto 0);
    tx       : out std_logic;
    busy     : out std_logic
  );
end entity;

architecture rtl of uart_tx is
  constant BAUD_DIV : integer := CLK_FREQ / BAUD;
  signal cnt  : integer range 0 to BAUD_DIV := 0;
  signal bitc : integer range 0 to 9 := 0;
  signal sh   : std_logic_vector(9 downto 0);
  signal act  : std_logic := '0';
begin
  process(clk)
  begin
    if rising_edge(clk) then
      if rst='1' then
        act <= '0';
        tx  <= '1';
      elsif tx_start='1' and act='0' then
        sh  <= '1' & tx_data & '0';
        act <= '1';
        cnt <= 0;
        bitc<= 0;
      elsif act='1' then
        if cnt=BAUD_DIV-1 then
          cnt <= 0;
          tx  <= sh(bitc);
          bitc<= bitc+1;
          if bitc=9 then
            act <= '0';
            tx  <= '1';
          end if;
        else
          cnt <= cnt+1;
        end if;
      end if;
    end if;
  end process;

  busy <= act;
end architecture;
