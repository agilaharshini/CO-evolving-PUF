library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity snn_core_learn is
  port (
    clk       : in  std_logic;
    rst       : in  std_logic;                     -- active HIGH reset
    spike_in  : in  std_logic_vector(15 downto 0); -- evolved challenge
    puf_resp  : in  std_logic;                     -- kept for compatibility
    spike_out : out std_logic_vector(15 downto 0)  -- SNN state (logged)
  );
end entity;

architecture rtl of snn_core_learn is
  signal weights  : std_logic_vector(15 downto 0) := x"1357";
  signal membrane : unsigned(15 downto 0) := (others => '0');
begin

  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        weights  <= x"1357";
        membrane <= (others => '0');
      else
        ------------------------------------------------------------------
        -- ? ONE-LINE LEAK (the only new line)
        ------------------------------------------------------------------
        membrane <= membrane - (membrane srl 3);   -- ~12.5% decay

        ------------------------------------------------------------------
        -- Accumulate input
        ------------------------------------------------------------------
        membrane <= membrane + unsigned(spike_in);

        ------------------------------------------------------------------
        -- Threshold spike + plasticity
        ------------------------------------------------------------------
        if membrane(15) = '1' then
          weights  <= weights xor spike_in;
          membrane <= (others => '0');
        end if;
      end if;
    end if;
  end process;

  spike_out <= weights;

end architecture;
