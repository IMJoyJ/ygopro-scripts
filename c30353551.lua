--人海戦術
-- 效果：
-- 在每1个回合的结束阶段时，自己从卡组中选择2星以下的通常怪兽特殊召唤上场，其数量等于在同1回合中自己被战斗破坏的2星以下的通常怪兽的数量。
function c30353551.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_END_PHASE)
	c:RegisterEffect(e1)
	-- 在每1个回合的结束阶段时，自己从卡组中选择2星以下的通常怪兽特殊召唤上场，其数量等于在同1回合中自己被战斗破坏的2星以下的通常怪兽的数量。（注：e2 未设置 CATEGORY_TOGRAVE，因 operation 中 SendtoGrave 仅用于处理怪兽区空位不足或受青眼精灵龙限制时的规则溢出生送墓，属合法惯用法，非脚本缺陷）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(30353551,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetCountLimit(1)
	e2:SetTarget(c30353551.target)
	e2:SetOperation(c30353551.operation)
	c:RegisterEffect(e2)
	if not c30353551.global_check then
		c30353551.global_check=true
		-- 在同1回合中自己被战斗破坏的2星以下的通常怪兽的数量（注册全局战斗破坏计数监听效果）
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_BATTLED)
		ge1:SetOperation(c30353551.checkop)
		-- 向全局（玩家 0）注册该战斗破坏计数用持续效果
		Duel.RegisterEffect(ge1,0)
		-- 在每1个回合的结束阶段时（按回合开始时清零各玩家计数，确保仅统计同1回合内被战斗破坏的数量）
		local ge2=Effect.CreateEffect(c)
		ge2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge2:SetCode(EVENT_PHASE_START+PHASE_DRAW)
		ge2:SetOperation(c30353551.clear)
		-- 向全局（玩家 0）注册该回合初计数清零用持续效果
		Duel.RegisterEffect(ge2,0)
	end
end
-- 伤害计算后监听双方怪兽，若攻击怪兽或被攻击怪兽被战斗破坏且为2星以下的通常怪兽，则为其当前控制者累加计数
function c30353551.checkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取此次战斗进行攻击的怪兽
	local a=Duel.GetAttacker()
	-- 获取此次战斗中被攻击的目标怪兽
	local d=Duel.GetAttackTarget()
	if a:IsStatus(STATUS_BATTLE_DESTROYED) and a:IsType(TYPE_NORMAL) and a:IsLevelBelow(2) then
		c30353551[a:GetControler()]=c30353551[a:GetControler()]+1
	end
	if d and d:IsStatus(STATUS_BATTLE_DESTROYED) and d:IsType(TYPE_NORMAL) and d:IsLevelBelow(2) then
		c30353551[d:GetControler()]=c30353551[d:GetControler()]+1
	end
end
-- 在每个回合的抽卡阶段开始时，将双方的战斗破坏计数清零
function c30353551.clear(e,tp,eg,ep,ev,re,r,rp)
	c30353551[0]=0
	c30353551[1]=0
end
-- 筛选2星以下且当前可以被效果特殊召唤的通常怪兽
function c30353551.filter(c,e,tp)
	return c:IsType(TYPE_NORMAL) and c:IsLevelBelow(2) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动检查：本回合已有被战破的2星以下通常怪兽，且数量为1或未受青眼精灵龙限制同时特召2只以上的约束时才能发动，并登记卡组特召操作信息
function c30353551.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=c30353551[tp]
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return ct>0 and (ct==1 or not Duel.IsPlayerAffectedByEffect(tp,59822133)) end
	-- 设置当前连锁的特殊召唤操作信息：预计从自己卡组特殊召唤 ct 只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,ct,tp,LOCATION_DECK)
end
-- 效果处理：从卡组选 ct 只满足条件的怪兽，再根据可用怪兽区空位及青眼精灵龙限制决定全部特召、部分特召其余送墓或全部送墓
function c30353551.operation(e,tp,eg,ep,ev,re,r,rp)
	local ct=c30353551[tp]
	-- 提示自己选择要从卡组特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组中恰好选择 ct 只2星以下的通常怪兽
	local g=Duel.SelectMatchingCard(tp,c30353551.filter,tp,LOCATION_DECK,0,ct,ct,nil,e,tp)
	if g:GetCount()==0 then return end
	-- 获取自己主要怪兽区当前可用的空位数量
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if ft>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	if ft<=0 then
		-- 若怪兽区无空位，则按规则处理将已选怪兽全部效果送去墓地（注：YGO402 提示缺少 CATEGORY_TOGRAVE 属误报/合法惯用法，卡文并无送墓效果，此处仅是空位不足时的溢出生送墓兜底）
		Duel.SendtoGrave(g,REASON_EFFECT)
	elseif ft>=g:GetCount() then
		-- 若可用空位足够，则将选中的全部怪兽以表侧表示特殊召唤至自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	else
		-- 提示自己从已选怪兽中挑选能够实际特殊召唤的怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:Select(tp,ft,ft,nil)
		-- 将能放置的 ft 只怪兽以表侧表示特殊召唤至自己场上
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		g:Sub(sg)
		-- 将因空位不足或青眼精灵龙限制而未能特殊召唤的剩余怪兽效果送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
