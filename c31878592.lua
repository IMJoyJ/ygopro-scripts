--方界領域
local s,id,o=GetID()
-- 初始化卡片效果：注册发动时的检索效果(e1)、场地存在期间双方怪兽间战斗伤变为0的效果(e2)、每回合1次从手卡无视条件特召方界怪兽的起动效果(e3)及怪兽战破时给予原控制者伤害的诱发效果(e4)
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：作为这张卡的发动时的效果处理，可以从卡组把1张4星以下的「方界」卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在场地区域存在，怪兽之间的战斗发生的对双方的战斗伤害变成0。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(s.filter)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ③：1回合1次，自己主要阶段才能发动。从手卡把1只「方界」怪兽无视召唤条件特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCountLimit(1)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	-- ④：怪兽被战斗破坏的场合发动。给与作为那些被破坏怪兽原本控制者的玩家对应怪兽原本攻击力合计数值的伤害。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,3))
	e4:SetCategory(CATEGORY_DAMAGE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_BATTLE_DESTROYED)
	e4:SetRange(LOCATION_FZONE)
	e4:SetCondition(s.damcon)
	e4:SetTarget(s.damtg)
	e4:SetOperation(s.damop)
	c:RegisterEffect(e4)
end
-- 过滤函数：判断是否为4星以下且可加入手卡的「方界」卡
function s.thfilter(c)
	return c:IsSetCard(0xe3) and c:IsLevelBelow(4) and c:IsAbleToHand()
end
-- e1的发动处理：检索卡组符合条件的「方界」卡，询问玩家是否选择1张加入手卡并展示给对方
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己卡组中所有满足s.thfilter条件的「方界」卡
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK,0,nil)
	-- 若卡组存在可检索卡，则询问玩家是否把其中1张加入手卡
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
		-- 向玩家发送提示：选择要加入手卡的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将选中的卡片加入自己手卡
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		-- 向对方玩家确认展示加入手卡的卡
		Duel.ConfirmCards(1-tp,sg)
	end
end
-- e2的目标过滤函数：当存在攻击目标怪兽时返回真，使怪兽之间的战斗不会产生战斗伤害
function s.filter(e,c)
	-- 获取当前的攻击目标怪兽
	local bc=Duel.GetAttackTarget()
	return bc
end
-- 过滤函数：判断是否为可无视召唤条件特殊召唤的「方界」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xe3) and c:IsCanBeSpecialSummoned(e,0,tp,true,false) and c:IsType(TYPE_MONSTER)
end
-- e3的效果对象检查：确认自己怪兽区有空位且手卡存在可特召的「方界」怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件时确认自己怪兽区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡是否存在满足s.spfilter条件的「方界」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置操作信息：将从自己手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- e3的效果处理：从自己手卡选择1只「方界」怪兽无视召唤条件表侧表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区域没有空位则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家发送提示：选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己手卡选择1只满足s.spfilter条件的「方界」怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽无视召唤条件表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP)
	end
end
-- 过滤函数：判断卡片在场上时的原卡片种类是否为怪兽
function s.cfilter(c)
	return c:GetPreviousTypeOnField()&TYPE_MONSTER~=0
end
-- 过滤函数：判断被战破的怪兽是否原攻击力大于0、通过表侧检查且原控制者为玩家p
function s.calfilter(c,p)
	-- 检查卡片原本攻击力大于0、满足covcheck检查且原控制者为指定玩家p
	return c:GetTextAttack()>0 and aux.covcheck(c) and c:IsPreviousControler(p)
end
-- e4的发动条件：检查被战斗破坏的卡中是否存在原场上为怪兽的卡
function s.damcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil)
end
-- e4的效果对象检查：按回合玩家顺序统计双方原控制被战破怪兽的原攻击力合计并记录到Label，随后设置伤害操作信息
function s.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local pct,player=0,0
	local map={}
	-- 按当前回合玩家优先的顺序遍历双方玩家
	for p in aux.TurnPlayers() do
		local dmg=0
		local dg=eg:Filter(s.calfilter,nil,p)
		if dg:GetCount()>0 then
			dmg=dg:GetSum(Card.GetTextAttack)
			pct=pct+1
			player=p
		end
		map[p]=dmg
	end
	e:SetLabel(map[tp],map[1-tp])
	if pct==2 then player=PLAYER_ALL end
	if pct>0 then
		-- 设置操作信息：将对对应玩家造成合计原攻击力数值的效果伤害
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,player,map[tp]+map[1-tp])
	end
end
-- e4的效果处理：读取Label中记录的双方伤害值并依次给予对应玩家效果伤害，最后触发伤害结算时点
function s.damop(e,tp,eg,ep,ev,re,r,rp)
	local dmg1,dmg2=e:GetLabel()
	local map={[tp]=dmg1,[1-tp]=dmg2}
	-- 按当前回合玩家优先的顺序遍历双方玩家
	for p in aux.TurnPlayers() do
		if map[p]>0 then
			-- 以分步模式给予玩家p对应数值的效果伤害
			Duel.Damage(p,map[p],REASON_EFFECT,true)
		end
	end
	-- 完成分步伤害处理并统一触发相关时点
	Duel.RDComplete()
end
