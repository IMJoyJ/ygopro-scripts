--クラスター・コンジェスター
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：自己场上没有连接怪兽存在，这张卡召唤·特殊召唤成功的场合才能发动。在自己场上把1只「拥塞器衍生物」（电子界族·暗·1星·攻/守0）特殊召唤。
-- ②：自己的连接怪兽被攻击的战斗步骤1次，把那只连接怪兽和墓地的这张卡除外才能发动。把最多有对方场上的连接怪兽数量的「拥塞器衍生物」在自己场上特殊召唤。
function c94703021.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：自己场上没有连接怪兽存在，这张卡召唤·特殊召唤成功的场合才能发动。在自己场上把1只「拥塞器衍生物」（电子界族·暗·1星·攻/守0）特殊召唤。（e1负责通常召唤成功时点，e2通过Clone负责特殊召唤成功时点）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,94703021)
	e1:SetCondition(c94703021.tkcon1)
	e1:SetTarget(c94703021.tktg1)
	e1:SetOperation(c94703021.tkop1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：自己的连接怪兽被攻击的战斗步骤1次，把那只连接怪兽和墓地的这张卡除外才能发动。把最多有对方场上的连接怪兽数量的「拥塞器衍生物」在自己场上特殊召唤。【缺陷提示】e3遗漏了SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)，详见第60行诊断。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetHintTiming(0,TIMING_BATTLE_PHASE)
	e3:SetCondition(c94703021.tkcon2)
	e3:SetCost(c94703021.tkcost2)
	e3:SetTarget(c94703021.tktg2)
	e3:SetOperation(c94703021.tkop2)
	c:RegisterEffect(e3)
end
-- 定义①效果的发动条件函数：检查自己怪兽区域不存在任何连接怪兽。
function c94703021.tkcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 统计自己怪兽区域的连接怪兽数量是否为0。
	return Duel.GetMatchingGroupCount(Card.IsType,tp,LOCATION_MZONE,0,nil,TYPE_LINK)==0
end
-- 定义①效果的目标函数：发动检查时要求自己怪兽区有空位，且玩家tp可以特殊召唤「拥塞器衍生物」。
function c94703021.tktg1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查玩家tp是否可以特殊召唤卡号94703022（电子界族·暗·1星·攻/守0）的衍生物。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,94703022,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_CYBERSE,ATTRIBUTE_DARK) end
	-- 登记当前连锁的特殊召唤操作信息（预计特殊召唤1只）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
	-- 登记当前连锁的衍生物生成操作信息（预计生成1只）。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,tp,0)
end
-- 定义①效果的处理函数：若自己怪兽区仍有空位且可以特殊召唤衍生物，则生成并表侧特殊召唤1只「拥塞器衍生物」。
function c94703021.tkop1(e,tp,eg,ep,ev,re,r,rp)
	-- 再次确认自己怪兽区域有空位且玩家tp可以特殊召唤「拥塞器衍生物」。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,94703022,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_CYBERSE,ATTRIBUTE_DARK) then
		-- 创建1只属于tp的「拥塞器衍生物」(94703022)。
		local tk=Duel.CreateToken(tp,94703022)
		-- 将创建的「拥塞器衍生物」以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tk,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果的发动条件函数：获取当前攻击对象at，检查at存在且位于自己场上的连接怪兽卡片组中。
function c94703021.tkcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前战斗中的攻击对象怪兽。
	local at=Duel.GetAttackTarget()
	-- 获取自己场上全部连接怪兽的卡片组。
	local g=Duel.GetMatchingGroup(Card.IsType,tp,LOCATION_MZONE,0,nil,TYPE_LINK)
	return at and g:IsContains(at)
end
-- 定义②效果的Cost函数：检查墓地的这张卡和被攻击的己方连接怪兽均可作为Cost除外，且该连接怪兽离场后自己怪兽区有空位；支付时将两者同时除外。
function c94703021.tkcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 调用aux.bfgcost的检查模式，确认墓地的这张卡可以作为Cost除外。
	if chk==0 then return aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,0)
		-- 确认攻击对象怪兽存在、可作为Cost除外，且其离场后自己怪兽区至少有1个空位。
		and Duel.GetAttackTarget() and Duel.GetAttackTarget():IsAbleToRemoveAsCost() and Duel.GetMZoneCount(tp,Duel.GetAttackTarget())>0 end
	-- 将墓地的这张卡与被攻击的己方连接怪兽组成卡片组g。
	local g=Group.FromCards(e:GetHandler(),Duel.GetAttackTarget())
	-- 以Cost原因将g中的2张卡表侧除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 定义②效果的目标函数：发动检查时要求对方场上存在至少1只连接怪兽，且玩家tp可以特殊召唤「拥塞器衍生物」。
function c94703021.tktg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方怪兽区域是否至少存在1只连接怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsType,tp,0,LOCATION_MZONE,1,nil,TYPE_LINK)
		-- 检查玩家tp是否可以特殊召唤「拥塞器衍生物」。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,94703022,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_CYBERSE,ATTRIBUTE_DARK) end
	-- 【真实缺陷 / YGO316】tktg2在顶层无条件声明了CATEGORY_SPECIAL_SUMMON（及下一行的CATEGORY_TOKEN），但效果e3完全遗漏了e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)。这会导致依赖GetCategory/IsHasCategory识别特殊召唤或衍生物效果的卡片及工具无法正确判定e3；应在e3注册时补上SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
	-- 登记当前连锁的衍生物生成操作信息（预计生成至少1只；同样因e3缺少SetCategory而未同步声明CATEGORY_TOKEN）。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,tp,0)
end
-- 定义②效果的处理函数：计算对方连接怪兽数与自己怪兽区空位数的较小值作为上限ct（若「青眼精灵龙」生效则上限强制为1），通过循环至少特召1只并可逐只选择是否继续，最后调用SpecialSummonComplete统一完成特殊召唤。
function c94703021.tkop2(e,tp,eg,ep,ev,re,r,rp)
	-- 若此时玩家tp不能特殊召唤「拥塞器衍生物」则直接终止处理。
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,94703022,0,TYPES_TOKEN_MONSTER,0,0,1,RACE_CYBERSE,ATTRIBUTE_DARK) then return end
	-- 计算最多可特殊召唤的衍生物数量ct：取对方连接怪兽数量与自己可用怪兽区空位数的较小值。
	local ct=math.min(Duel.GetMatchingGroupCount(Card.IsType,tp,0,LOCATION_MZONE,nil,TYPE_LINK),(Duel.GetLocationCount(tp,LOCATION_MZONE)))
	if ct<1 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ct=1 end
	repeat
		-- 创建1只属于tp的「拥塞器衍生物」(94703022)。
		local token=Duel.CreateToken(tp,94703022)
		-- 将创建的「拥塞器衍生物」以Step方式表侧特殊召唤到自己场上。
		Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
		ct=ct-1
	-- 每特殊召唤1只后减少剩余数量ct，直到ct归零或玩家选择不再继续特殊召唤。
	until ct<=0 or not Duel.SelectYesNo(tp,aux.Stringid(94703021,0))  --"是否继续特殊召唤？"
	-- 统一结算并完成本循环中所有Step特殊召唤的衍生物。
	Duel.SpecialSummonComplete()
end
