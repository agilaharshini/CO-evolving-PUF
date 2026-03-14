library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity snn_core_simple is
  generic(
    N_INPUTS  : integer := 16;
    N_NEURONS : integer := 6
  );
  port(
    clk       : in  std_logic;
    rst       : in  std_logic;
    spike_in  : in  std_logic_vector(N_INPUTS-1 downto 0);
    spike_out : out std_logic_vector(N_NEURONS-1 downto 0)
  );
end entity;

architecture rtl of snn_core_simple is
  signal acc : unsigned(7 downto 0) := (others=>'0');
begin
  process(clk)
    variable pop : integer;
  begin
    if rising_edge(clk) then
      if rst='1' then
        acc <= (others=>'0');
        spike_out <= (others=>'0');
      else
        pop := 0;
        for i in 0 to N_INPUTS-1 loop
          if spike_in(i)='1' then pop := pop + 1; end if;
        end loop;

        acc <= acc + to_unsigned(pop,8);

        for n in 0 to N_NEURONS-1 loop
          if acc > to_unsigned(20 + n*4,8) then
            spike_out(n) <= '1';
          else
            spike_out(n) <= '0';
          end if;
        end loop;
      end if;
    end if;
  end process;
end architecture;
