package javaMotDatabasen;

import jakarta.persistence.*;

@Entity //Klass som representerar data i DB.
@Table(name = "pet")  //Annoterar vilken tabell klassen är mapped till.
public class Pet {

    @Id   //Denna annotering måste finnas, för att avgöra vilket attribut som motsvarar primaryKey
    @GeneratedValue(strategy = GenerationType.IDENTITY) //Annoterar att Id ska genereras automatiskt.
    @Column(name = "pet_id")
    private Integer petId;

    private String name;

    @Column(name = "species_id")
    private int speciesId;

    //Hibernate hämtar varje rad som ett pet object. Men jag vill att när print() kallas,
    //få ut innehållet (informationen jag eftersöker) istället för minnesadressen (lagringsplatsen).
    //Därför behövs nedanstående @Override metod.
    @Override
    public String toString() {
        return petId + " " + name + " " + speciesId;
    }

}

