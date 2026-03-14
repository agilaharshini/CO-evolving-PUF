library ieee;
use ieee.std_logic_1164.all;

entity top_real is
  port (
    CLK100MHZ : in  std_logic;
    btnR      : in  std_logic;                    -- active HIGH reset
    uart_tx_p : out std_logic;
    led       : out std_logic_vector(15 downto 0)
  );
end entity;

architecture rtl of top_real is

  ------------------------------------------------------------------
  -- Clock / Reset
  ------------------------------------------------------------------
  signal clk : std_logic;
  signal rst : std_logic;

  ------------------------------------------------------------------
  -- Core signals
  ------------------------------------------------------------------
  signal lfsr_chal     : std_logic_vector(15 downto 0);
  signal snn_feedback : std_logic_vector(15 downto 0);
  signal evo_challenge: std_logic_vector(15 downto 0);
  signal evo_next     : std_logic_vector(15 downto 0);
  signal puf_resp     : std_logic;
  signal epoch        : std_logic := '0';

  ------------------------------------------------------------------
  -- UART signals
  ------------------------------------------------------------------
  signal tx_data  : std_logic_vector(7 downto 0);
  signal tx_start : std_logic;
  signal tx_busy  : std_logic;
  signal tx_state : integer range 0 to 6 := 0;

begin

  clk <= CLK100MHZ;
  rst <= btnR;

  ------------------------------------------------------------------
  -- Epoch counter (temporal evolution)
  ------------------------------------------------------------------
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        epoch <= '0';
      else
        epoch <= not epoch;
      end if;
    end if;
  end process;

  ------------------------------------------------------------------
  -- LFSR
  ------------------------------------------------------------------
  lfsr_inst : entity work.lfsr16
    port map (
      clk   => clk,
      rst   => rst,
      en    => '1',
      out_q => lfsr_chal
    );

  ------------------------------------------------------------------
  -- EVOLUTION LOGIC (COMBINATIONAL)
  -- NO feedback loop, NO multi-driver
  ------------------------------------------------------------------
  evo_next <= (lfsr_chal xor snn_feedback) xor
              (epoch & (15 downto 1 => '0'));

  ------------------------------------------------------------------
  -- REGISTERED evolution (breaks timing loop)
  ------------------------------------------------------------------
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        evo_challenge <= (others => '0');
      else
        evo_challenge <= evo_next;
      end if;
    end if;
  end process;

  ------------------------------------------------------------------
  -- Arbiter PUF
  ------------------------------------------------------------------
  puf_inst : entity work.arbiter_puf_top
    port map (
      clk       => clk,
      challenge => evo_challenge,
      response  => puf_resp
    );

  ------------------------------------------------------------------
  -- Learning SNN
  ------------------------------------------------------------------
  snn_inst : entity work.snn_core_learn
    port map (
      clk       => clk,
      rst       => rst,
      spike_in  => evo_challenge,
      puf_resp  => puf_resp,
      spike_out => snn_feedback
    );

  ------------------------------------------------------------------
  -- UART TX
  ------------------------------------------------------------------
  uart_inst : entity work.uart_tx
    port map (
      clk      => clk,
      rst      => rst,
      tx_start => tx_start,
      tx_data  => tx_data,
      tx       => uart_tx_p,
      busy     => tx_busy
    );

  ------------------------------------------------------------------
  -- UART FSM : sends
  -- challenge[15:8], challenge[7:0], puf, snn[7:0], evolved[15:8], evolved[7:0]
  ------------------------------------------------------------------
  process(clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        tx_state <= 0;
        tx_start <= '0';
      else
        tx_start <= '0';

        case tx_state is
          when 0 =>
            if tx_busy = '0' then
              tx_data  <= lfsr_chal(15 downto 8);
              tx_start <= '1';
              tx_state <= 1;
            end if;

          when 1 =>
            if tx_busy = '0' then
              tx_data  <= lfsr_chal(7 downto 0);
              tx_start <= '1';
              tx_state <= 2;
            end if;

          when 2 =>
            if tx_busy = '0' then
              tx_data  <= "0000000" & puf_resp;
              tx_start <= '1';
              tx_state <= 3;
            end if;

          when 3 =>
            if tx_busy = '0' then
              tx_data  <= snn_feedback(7 downto 0);
              tx_start <= '1';
              tx_state <= 4;
            end if;

          when 4 =>
            if tx_busy = '0' then
              tx_data  <= evo_challenge(15 downto 8);
              tx_start <= '1';
              tx_state <= 5;
            end if;

          when 5 =>
            if tx_busy = '0' then
              tx_data  <= evo_challenge(7 downto 0);
              tx_start <= '1';
              tx_state <= 6;
            end if;

          when 6 =>
            if tx_busy = '0' then
              tx_state <= 0;
            end if;

          when others =>
            tx_state <= 0;
        end case;
      end if;
    end if;
  end process;

  ------------------------------------------------------------------
  -- LEDs
  ------------------------------------------------------------------
  led(0) <= puf_resp;
  led(15 downto 1) <= snn_feedback(14 downto 0);

end architecture;
