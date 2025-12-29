package com.team.expensemanager.config;

import com.fasterxml.jackson.datatype.hibernate7.Hibernate7Module;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class JacksonConfig {

  @Bean
  public Hibernate7Module hibernate7Module() {
    Hibernate7Module m = new Hibernate7Module();
    m.disable(Hibernate7Module.Feature.FORCE_LAZY_LOADING);
    return m;
  }
}
