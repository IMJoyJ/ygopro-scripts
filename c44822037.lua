--碑像の天使－アズルーン
-- 效果：
-- ①：这张卡发动后变成效果怪兽（天使族·光·4星·攻/守1800）在怪兽区域特殊召唤（也当作陷阱卡使用）。
-- ②：这张卡是已用这张卡的效果特殊召唤的场合，1回合1次，对方把怪兽特殊召唤之际，把从魔法与陷阱区域特殊召唤的自己的怪兽区域1张永续陷阱卡送去墓地才能发动。那次特殊召唤无效，那些怪兽破坏。
-- ③：这张卡被战斗破坏时才能发动。把让这张卡破坏的怪兽破坏。
function c44822037.initial_effect(c)
	-- ①：这张卡发动后变成效果怪兽（天使族·光·4星·攻/守1800）在怪兽区域特殊召唤（也当作陷阱卡使用）。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c44822037.target)
	e1:SetOperation(c44822037.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡是已用这张卡的效果特殊召唤的场合，1回合1次，对方把怪兽特殊召唤之际，把从魔法与陷阱区域特殊召唤的自己的怪兽区域1张永续陷阱卡送去墓地才能发动。那次特殊召唤无效，那些怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(44822037,0))
	e2:SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_SPSUMMON)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c44822037.discon)
	e2:SetCost(c44822037.discost)
	e2:SetTarget(c44822037.distg)
	e2:SetOperation(c44822037.disop)
	c:RegisterEffect(e2)
	-- ③：这张卡被战斗破坏时才能发动。把让这张卡破坏的怪兽破坏。[真实缺陷-YGO402] e3 的 SetCategory 误写成了 CATEGORY_TOGRAVE，漏掉了 CATEGORY_DESTROY，与 destg/desop 中的破坏操作严重不符，会导致依赖效果分类检查的机制或 AI 将此破坏效果误判为送去墓地效果。正确做法是改为 e3:SetCategory(CATEGORY_DESTROY)。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(44822037,1))
	e3:SetCategory(CATEGORY_TOGRAVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_DESTROYED)
	e3:SetTarget(c44822037.destg)
	e3:SetOperation(c44822037.desop)
	c:RegisterEffect(e3)
end
-- 定义①效果（卡片发动）的对象/发动检查函数：检查是否已完成发动检查、怪兽区是否有空位，以及玩家能否按参数将此卡作为陷阱怪兽特殊召唤。
function c44822037.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked()
		-- 检查自己怪兽区域至少有1个可用空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查玩家能否将此卡号按天使族·光·4星·攻守1800的效果怪兽型陷阱怪兽特殊召唤到自己场上。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,44822037,0,TYPES_EFFECT_TRAP_MONSTER,1800,1800,4,RACE_FAIRY,ATTRIBUTE_LIGHT) end
	-- 设置当前连锁的操作信息：分类为特殊召唤，目标为这张卡自身。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数：再次确认可特殊召唤后，为此卡附加效果怪兽与陷阱属性并特殊召唤到怪兽区。
function c44822037.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次检查玩家是否仍能按指定参数将此卡作为陷阱怪兽特殊召唤，否则中断处理。
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,44822037,0,TYPES_EFFECT_TRAP_MONSTER,1800,1800,4,RACE_FAIRY,ATTRIBUTE_LIGHT) then return end
	c:AddMonsterAttribute(TYPE_EFFECT+TYPE_TRAP)
	-- 将这张卡以自身效果特殊召唤（SUMMON_VALUE_SELF）的标记表侧表示特殊召唤到自己怪兽区域，并无视苏生限制以外的召唤条件检查。
	Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,true,false,POS_FACEUP)
end
-- 定义②效果的发动条件函数：确认是对方特殊召唤怪兽之际、当前无正在处理的连锁，且此卡是由自身效果特殊召唤上场的。
function c44822037.discon(e,tp,eg,ep,ev,re,r,rp)
	local se=e:GetHandler():GetSpecialSummonInfo(SUMMON_INFO_REASON_EFFECT)
	-- 检查召唤方为对方、当前连锁数为0，且此卡的特殊召唤原因效果由自身发动。
	return tp~=ep and Duel.GetCurrentChain()==0 and se and se:GetHandler()==e:GetHandler()
end
-- 定义②效果的代价过滤函数：检查卡片是否表侧表示、可作为代价送去墓地、是从魔法与陷阱区域特殊召唤而来，且同时具有陷阱与永续类型。
function c44822037.discfilter(c)
	return c:IsFaceup() and c:IsAbleToGraveAsCost() and c:IsSummonLocation(LOCATION_SZONE) and (c:GetType()&(TYPE_TRAP+TYPE_CONTINUOUS))==TYPE_TRAP+TYPE_CONTINUOUS
end
-- 定义②效果的发动代价函数：从自己怪兽区选择1张满足条件的永续陷阱卡作为代价送去墓地。
function c44822037.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己怪兽区是否存在至少1张可作为代价送去墓地的永续陷阱怪兽卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c44822037.discfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向玩家发出提示信息：请选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己怪兽区选择1张满足条件的永续陷阱怪兽卡。
	local g=Duel.SelectMatchingCard(tp,c44822037.discfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 以代价原因将选中的卡片送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- 定义②效果的对象/发动检查函数：始终允许发动，并设置无效召唤与破坏的操作信息。
function c44822037.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：分类为无效召唤，目标为正在特殊召唤的怪兽组 eg。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,eg,eg:GetCount(),0,0)
	-- 设置当前连锁的操作信息：分类为破坏，目标为正在特殊召唤的怪兽组 eg。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,eg:GetCount(),0,0)
end
-- 定义②效果的处理函数：使那次特殊召唤无效，并将那些怪兽以效果原因破坏。
function c44822037.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使正在进行特殊召唤的怪兽组 eg 的召唤无效。
	Duel.NegateSummon(eg)
	-- 以效果原因破坏被无效召唤的怪兽组 eg。
	Duel.Destroy(eg,REASON_EFFECT)
end
-- 定义③效果的对象/发动检查函数：获取战斗对手怪兽，若仍在战斗相关联状态则允许发动并设置破坏操作信息。
function c44822037.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetHandler():GetBattleTarget()
	if chk==0 then return tc and tc:IsRelateToBattle() end
	-- 设置当前连锁的操作信息：分类为破坏，目标为让这张卡被战斗破坏的怪兽 tc。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
end
-- 定义③效果的处理函数：若战斗对手怪兽仍与战斗相关联，则将其以效果原因破坏。
function c44822037.desop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetBattleTarget()
	if tc and tc:IsRelateToBattle() then
		-- [真实缺陷-YGO402] 以效果原因破坏战斗对手怪兽 tc。但所属效果 e3 在 initial_effect 第28行误写了 e3:SetCategory(CATEGORY_TOGRAVE) 而缺少 CATEGORY_DESTROY，导致依赖效果分类判断的机制或 AI 误将该破坏效果识别为送去墓地效果，应修正为 e3:SetCategory(CATEGORY_DESTROY)。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
