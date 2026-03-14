library ieee;
use ieee.std_logic_1164.all;

entity arbiter_chain is
  generic (
    STAGES : integer := 16
  );
  port (
    clk       : in  std_logic;
    challenge : in  std_logic_vector(STAGES-1 downto 0);
    resp      : out std_logic
  );
end entity;

architecture rtl of arbiter_chain is
  signal p, q : std_logic_vector(STAGES downto 0);
begin
  process(clk)
  begin
    if rising_edge(clk) then
      p(0) <= '0';
      q(0) <= '1';

      for i in 0 to STAGES-1 loop
        if challenge(i) = '1' then
          p(i+1) <= q(i);
          q(i+1) <= p(i);
        else
          p(i+1) <= p(i);
          q(i+1) <= q(i);
        end if;
      end loop;

      resp <= p(STAGES) xor q(STAGES);
    end if;
  end process;
end architecture;
