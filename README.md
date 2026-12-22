# Compute Lab · Microsserviços privados na AWS

Arquitetura em Terraform para serviços no ECS Fargate e um cluster EKS opcional na mesma VPC. O exemplo inicial usa Nginx como serviço HTTP de teste. A configuração foi verificada com o provedor AWS simulado, sem criar recursos na nuvem.

```mermaid
flowchart TB
  subgraph VPC["VPC 10.42.0.0/16"]
    DNS[Cloud Map · DNS privado] --> ECS[ECS Fargate]
    ECS --> A[Sub-rede privada A]
    ECS --> B[Sub-rede privada B]
    K[EKS opcional · API privada] --> A
    K --> B
    A --> NA[NAT na zona A]
    B --> NB[NAT na zona B]
    NA --> IGW[Internet Gateway]
    NB --> IGW
  end
```

## Como verificar sem credenciais

Use Terraform 1.9 ou superior, Bash e acesso ao registro de provedores. O arquivo de dependências fixa o AWS 6.75.0.

```bash
bash verify.sh
```

O script confere a formatação, inicializa sem backend remoto, valida a configuração e executa sete planos com `mock_provider`. Confira [os testes](tests/topology.tftest.hcl) e o [resultado obtido](docs/test-results.txt).

## Decisões de arquitetura

| Componente | Regra operacional |
| --- | --- |
| Rede | Duas zonas distintas na mesma região. Cada zona tem uma sub-rede pública para saída por NAT e outra privada para workloads. |
| ECS | Cada entrada de `services` cria uma definição de tarefa, serviço, grupo de segurança, registro DNS e grupo de logs. Fargate usa 256 unidades de CPU e 512 MiB por tarefa, sem IP público. |
| Descoberta | O Cloud Map publica registros A privados com TTL de 15 segundos. O serviço padrão atende em `web.compute-lab.internal:8080` dentro da VPC. |
| Entrada | Cada serviço aceita TCP na porta configurada a partir da VPC. Não há balanceador público. A saída permite IPv4 via NAT. |
| Implantação | De duas a seis réplicas por serviço. O circuito de implantação permite rollback em falha. O CloudWatch retém logs por 14 dias. |
| EKS | `enable_eks = false` por padrão. Quando habilitado, a API é privada. Um grupo gerenciado começa com dois nós e permite de dois a quatro. O ajuste automático depende de um controlador adicional. |

## Configurar serviços

Exemplo de entradas para um cenário híbrido. Substitua as imagens de demonstração pelas imagens dos serviços. Cada aplicação precisa escutar a porta declarada.

```hcl
enable_eks = true
services = {
  storefront = { image = "demo/store:1", port = 8080, replicas = 3 }
  cart       = { image = "demo/cart:2", port = 8081, replicas = 2 }
}
```

As portas devem ser inteiras de 1024 a 65535. O módulo rejeita imagens sem versão e a tag `latest`. Para implantações reproduzíveis, prefira digest. Os outputs são `internal_targets`, `vpc_id` e `eks_name`.

## Antes de uma implantação real

Revise custos de NAT, endereços, computação, EKS, DNS e logs. O laboratório usa estado local. Defina armazenamento de estado e controle de acesso antes de trabalhar em equipe. A ordem das zonas afeta os CIDRs. Verifique as zonas disponíveis, cotas, conectividade privada e disponibilidade das imagens na região escolhida.

O criador do cluster recebe acesso administrativo inicial. O acesso ao endpoint requer uma rota para a VPC. O [portal de ambientes](https://github.com/demetriusvasconcelosdev/platform-workspaces) e a [esteira GitOps](https://github.com/demetriusvasconcelosdev/delivery-gitops) podem ser instalados depois, com seus componentes e permissões próprios. Os testes simulados não verificam IAM efetivo, conectividade ou disponibilidade na AWS.

## Fronteiras dos módulos

As [entradas](variables.tf) são o contrato do ambiente. A validação de capacidade, imagem, região e zonas acontece antes do provisionamento. A [composição raiz](main.tf) injeta os dados da rede nos consumidores. Os módulos de computação são independentes um do outro.

- [Rede](modules/network/main.tf) controla endereçamento e saída. A lista de sub-redes privadas só fica disponível após as associações das tabelas de rotas.
- [ECS](modules/ecs/main.tf) recebe VPC, CIDR, sub-redes e mapa de serviços. Expõe a capacidade, o endereço interno e a configuração de IP público de cada serviço.
- [EKS](modules/eks/main.tf) recebe sub-redes e a decisão de habilitar o cluster. Expõe nome, quantidade de grupos e política do endpoint.

Os [blocos moved](migrations.tf) mapeiam os endereços da primeira versão para os módulos. Se já existir estado, revise um plano real antes de aplicar. Os planos simulados exercitam a topologia e as políticas de entrada, sem migração de estado real.
