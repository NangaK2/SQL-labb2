package javaMotDatabasen;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.persistence.Persistence;

import java.util.List;
import java.util.Map;

public class JpaPets {

    static void main() {

        String password = System.getenv("DB_PASSWORD");
        EntityManager em = null;

        EntityManagerFactory emf = Persistence.createEntityManagerFactory(
                "vetclinic",
                Map.of("jakarta.persistence.jdbc.password", password));
        em = emf.createEntityManager();

        List<Pet> pets =
                em.createQuery("FROM Pet",
                                Pet.class)
                        .getResultList();

        pets.forEach(System.out::println);
        em.close();
    }
}

/* Fråga 7.
JDBC SQL:
SELECT * FROM pet;

Hibernate/JPA genererade SQL:
select
 p1_0.pet_id,
 p1_0.name,
 p1_0.species
from
 pet p1_0

---- Skillnad ---
I JDBC skrev jag SQL-frågan själv och exekverade den direkt mot databasen.
I JPA/Hibernate arbetade jag med Java-objekt (entiteten Pet) och Hibernate genererade SQL automatiskt.
SQL-frågan som Hibernate skapade var mer detaljerad eftersom den baserades på entitetens mappning mot databasen.
JDBC ger större kontroll över den exakta SQL som körs,
medan JPA/Hibernate minskar mängden kod genom att hantera SQL-genereringen automatiskt.

 */
