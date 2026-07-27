@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Report - Get active agent data'
@Metadata.ignorePropagatedAnnotations: true
define view entity /EACM/I_AGENTDATA
    as select from /eacm/zpraa as Agent
              join /EACM/I_ACTIVEAGENT as Active
                on Active.zcdaz = Agent.zcdaz
               and Active.erdat = Agent.erdat
   left outer join /eacm/zpr02 as AgentType
                on AgentType.ztpag = Agent.ztpag
{
    key Agent.zcdaz      as zcdaz,
        Agent.name1      as name1,
        Agent.ztpag      as ztpag,
        AgentType.zdeag  as Zdeag
}
where Agent.zcdaz is not null
  and Agent.zstre <> 'A'
  and Agent.zstre <> 'S'
 