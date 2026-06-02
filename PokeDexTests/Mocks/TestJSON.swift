//
//  TestJSON.swift
//  PokeDex
//
//  Created by Gustavo Carreño on 6/01/26.
//  Copyright © 2026
//

import Foundation

/// Test JSON that mimics the real PokéAPI responses.
enum TestJSON {
    static func detail(id: Int, name: String, type1: String, type2: String?) -> Data {
        var typesJSON = #"{ "slot": 1, "type": { "name": "\#(type1)", "url": "" } }"#
        if let type2 {
            typesJSON += #", { "slot": 2, "type": { "name": "\#(type2)", "url": "" } }"#
        }
        let json = #"""
        {
          "id": \#(id),
          "name": "\#(name)",
          "base_experience": 64,
          "height": 7,
          "weight": 69,
          "types": [ \#(typesJSON) ],
          "abilities": [
            { "ability": { "name": "overgrow", "url": "" } },
            { "ability": { "name": "chlorophyll", "url": "" } }
          ],
          "stats": [
            { "base_stat": 45, "stat": { "name": "hp", "url": "" } },
            { "base_stat": 49, "stat": { "name": "attack", "url": "" } }
          ],
          "sprites": {
            "front_default": "https://img/\#(id).png",
            "other": {
              "official-artwork": { "front_default": "https://img/official/\#(id).png" }
            }
          }
        }
        """#
        return Data(json.utf8)
    }

    /// Listing with `next` non-nil (there are more pages) and two results.
    static func list(next: Bool) -> Data {
        let nextValue = next ? "\"https://pokeapi.co/api/v2/pokemon?offset=2&limit=2\"" : "null"
        let json = #"""
        {
          "count": 2,
          "next": \#(nextValue),
          "previous": null,
          "results": [
            { "name": "bulbasaur", "url": "https://pokeapi.co/api/v2/pokemon/1/" },
            { "name": "ivysaur", "url": "https://pokeapi.co/api/v2/pokemon/2/" }
          ]
        }
        """#
        return Data(json.utf8)
    }

    /// Dictionary of responses by path for the `MockAPIClient`.
    static func species(chainID: Int) -> Data {
        Data(#"{ "evolution_chain": { "url": "https://pokeapi.co/api/v2/evolution-chain/\#(chainID)/" } }"#.utf8)
    }

    /// Linear chain bulbasaur → ivysaur → venusaur.
    static func evolutionChain() -> Data {
        let json = #"""
        {
          "chain": {
            "species": { "name": "bulbasaur", "url": "https://pokeapi.co/api/v2/pokemon-species/1/" },
            "evolves_to": [
              {
                "species": { "name": "ivysaur", "url": "https://pokeapi.co/api/v2/pokemon-species/2/" },
                "evolves_to": [
                  {
                    "species": { "name": "venusaur", "url": "https://pokeapi.co/api/v2/pokemon-species/3/" },
                    "evolves_to": []
                  }
                ]
              }
            ]
          }
        }
        """#
        return Data(json.utf8)
    }

    /// Dictionary of responses by path for the `MockAPIClient`.
    static func responses(next: Bool) -> [String: Data] {
        [
            "pokemon": list(next: next),
            "pokemon/1": detail(id: 1, name: "bulbasaur", type1: "grass", type2: "poison"),
            "pokemon/2": detail(id: 2, name: "ivysaur", type1: "grass", type2: "poison"),
            "pokemon-species/1": species(chainID: 1),
            "evolution-chain/1": evolutionChain()
        ]
    }
}
