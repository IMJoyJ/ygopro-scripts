--星墜つる地に立つ閃珖
-- 效果：
-- 「立于星坠之地的闪珖」在1回合只能发动1张。
-- ①：特殊召唤的对方怪兽的直接攻击宣言时，那只怪兽的攻击力是自己基本分以上的场合才能发动。那次攻击无效，自己从卡组抽1张。那之后，可以从自己的额外卡组·墓地选1只「星尘」怪兽特殊召唤。
function c20590784.initial_effect(c)
	-- 「立于星坠之地的闪珖」在1回合只能发动1张。①：特殊召唤的对方怪兽的直接攻击宣言时，那只怪兽的攻击力是自己基本分以上的场合才能发动。那次攻击无效，自己从卡组抽1张。那之后，可以从自己的额外卡组·墓地选1只「星尘」怪兽特殊召唤。【真实脚本缺陷 - YGO265】e1:SetCategory 未包含 CATEGORY_GRAVE_SPSUMMON 且 target 未调用 SetOperationInfo 标注 LOCATION_GRAVE，详见第38行说明。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCountLimit(1,20590784+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c20590784.condition)
	e1:SetTarget(c20590784.target)
	e1:SetOperation(c20590784.activate)
	c:RegisterEffect(e1)
end
-- 检查①效果发动条件：攻击怪兽由对方控制且无攻击对象（即对方怪兽直接攻击宣言）
function c20590784.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗宣言攻击的怪兽
	local at=Duel.GetAttacker()
	-- 判定攻击怪兽属于对方且攻击对象为空（直接攻击）
	return at:IsControler(1-tp) and Duel.GetAttackTarget()==nil
end
-- 检查①效果发动目标：己方可抽1张、攻击怪兽仍在场、攻击力不低于己方基本分且为特殊召唤的怪兽（【真实脚本缺陷 - YGO265】缺少 SetOperationInfo 标注 CATEGORY_DRAW 及含 LOCATION_GRAVE 的 CATEGORY_SPECIAL_SUMMON）。
function c20590784.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取本次战斗宣言攻击的怪兽
	local at=Duel.GetAttacker()
	-- 检测己方玩家是否可以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1)
		-- 判定攻击怪兽仍在场上且其当前攻击力大于等于己方当前基本分
		and at:IsOnField() and at:GetAttack()>=Duel.GetLP(tp)
		and at:IsSummonType(SUMMON_TYPE_SPECIAL) end
end
-- 过滤函数：筛选「星尘」(0xa3) 怪兽且在墓地/额外卡组有对应空格可供特殊召唤
function c20590784.filter(c,e,tp)
	return c:IsSetCard(0xa3) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 若怪兽在墓地，则要求自己主要怪兽区有空位
		and (c:IsLocation(LOCATION_GRAVE) and Duel.GetMZoneCount(tp)>0
			-- 若怪兽在额外卡组，则要求自己有可供该额外怪兽出场的空格
			or c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0)
end
-- 执行①效果处理：无效攻击并抽1张卡，之后可选从额外卡组·墓地特殊召唤1只「星尘」怪兽
function c20590784.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 先无效本次攻击，若成功且己方成功抽出1张卡则继续后续处理
	if Duel.NegateAttack() and Duel.Draw(tp,1,REASON_EFFECT)~=0 then
		-- 获取自己墓地·额外卡组中满足 filter 且不受王家长眠之谷影响的「星尘」怪兽
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c20590784.filter),tp,LOCATION_GRAVE+LOCATION_EXTRA,0,nil,e,tp)
		-- 若存在可特召怪兽，询问己方是否要进行特殊召唤
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(20590784,0)) then  --"是否要特殊召唤？"
			-- 中断效果处理，使之后的特殊召唤视为与抽卡不同时处理
			Duel.BreakEffect()
			-- 提示己方玩家选择要特殊召唤的怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 将选中的「星尘」怪兽表侧表示特殊召唤到自己场上。【真实脚本缺陷 - YGO265】此非取对象效果可能从墓地特殊召唤怪兽，但 e1:SetCategory 未包含 CATEGORY_GRAVE_SPSUMMON 且 c20590784.target 未调用 SetOperationInfo 标注 LOCATION_GRAVE（按官方 FAQ fid=23215，只要包含墓地特召处理即属对应效果），会导致《屋敷童》《闭锁世界的冥神》等卡无法正常连锁。应补上 CATEGORY_GRAVE_SPSUMMON 及对应的 SetOperationInfo。
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
