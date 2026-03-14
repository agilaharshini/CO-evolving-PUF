library ieee;
use ieee.std_logic_1164.all;

entity arbiter_puf_top is
  generic (
    CHAINS : integer := 16;
    STAGES : integer := 16
  );
  port (
    challenge : in  std_logic_vector(STAGES-1 downto 0);
    response  : out std_logic
  );
end entity;

architecture rtl of arbiter_puf_top is
  signal r : std_logic_vector(CHAINS-1 downto 0);
begin
  gen: for i in 0 to CHAINS-1 generate
    a: entity work.arbiter_chain
      generic map (STAGES => STAGES)
      port map (
        challenge => challenge,
        resp      => r(i)
      );
  end generate;

  response <= r(0) xor r(CHAINS-1);
end architecture;
