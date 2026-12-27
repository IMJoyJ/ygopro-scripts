--漆黒の魔王 LV4
-- 效果：
-- 这张卡战斗破坏的对方怪兽的效果无效化。这张卡战斗破坏怪兽的下次的自己回合的准备阶段时，可以把这张卡送去墓地从手卡·卡组特殊召唤1只「漆黑之魔王 LV6」。
function c85313220.initial_effect(c)
	-- 这张卡战斗破坏的对方怪兽的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_BATTLED)
	-- 【脚本缺陷/无效代码（YGO332）】单卡连续事件效果 e1（EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS）设置了 SetRange(LOCATION_MZONE)，但未设置 EFFECT_FLAG_SINGLE_RANGE；根据 ocgcore/effect.cpp，缺少该标志时引擎不会检查此 SetRange。由于 EVENT_BATTLED 仅在战斗时触发，实际游戏行为不受影响，但该行属于无效冗余代码，建议删除
	e1:SetRange(LOCATION_MZONE)
	e1:SetOperation(c85313220.disop)
	c:RegisterEffect(e1)
	-- 记录这张卡战斗破坏怪兽的标记，持续到下次自己回合结束阶段（供下次自己准备阶段发动升级效果检测）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	-- 【脚本缺陷/无效代码（YGO332）】单卡连续事件效果 e2（EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS）设置了 SetRange(LOCATION_MZONE)，但未设置 EFFECT_FLAG_SINGLE_RANGE；根据 ocgcore/effect.cpp，缺少该标志时引擎不会检查此 SetRange。由于 EVENT_BATTLE_DESTROYING 仅在战斗破坏怪兽时触发，实际游戏行为不受影响，但该行属于无效冗余代码，建议删除
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetOperation(c85313220.btop)
	c:RegisterEffect(e2)
	-- 这张卡战斗破坏怪兽的下次的自己回合的准备阶段时，可以把这张卡送去墓地从手卡·卡组特殊召唤1只「漆黑之魔王 LV6」。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(85313220,0))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetCondition(c85313220.spcon)
	e3:SetCost(c85313220.spcost)
	e3:SetTarget(c85313220.sptg)
	e3:SetOperation(c85313220.spop)
	c:RegisterEffect(e3)
end
c85313220.lvup={12817939}
-- e1 的处理函数：伤害计算后找出对方战斗怪兽，若对方怪兽被战斗破坏且自身未被战斗破坏，则赋予其效果无效化
function c85313220.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次战斗的攻击对象怪兽
	local d=Duel.GetAttackTarget()
	-- 如果攻击对象是这张卡自身（即这张卡是被攻击方），则改为获取攻击怪兽
	if d==c then d=Duel.GetAttacker() end
	if d and d:IsStatus(STATUS_BATTLE_DESTROYED) and not c:IsStatus(STATUS_BATTLE_DESTROYED) then
		-- 这张卡战斗破坏的对方怪兽的效果无效化。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+0x17a0000)
		d:RegisterEffect(e1)
	end
end
-- e2 的处理函数：给这张卡自身注册标识效果（85313220），重置时机为离场或经过2个自己回合结束阶段
function c85313220.btop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(85313220,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_SELF_TURN,0,2)
end
-- e3 的发动条件：当前为自己回合且这张卡拥有战斗破坏怪兽后留下的标识效果
function c85313220.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定回合玩家为自己（tp）且自身带有标识效果 85313220
	return tp==Duel.GetTurnPlayer() and e:GetHandler():GetFlagEffect(85313220)~=0
end
-- e3 的发动代价：将这张卡自身作为代价送去墓地
function c85313220.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将这张卡自身以代价原因（REASON_COST）送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 过滤函数：判定卡片是否为「漆黑之魔王 LV6」（12817939）且可无视召唤条件与苏生限制特殊召唤
function c85313220.spfilter(c,e,tp)
	return c:IsCode(12817939) and c:IsCanBeSpecialSummoned(e,0,tp,true,true)
end
-- e3 的 Target 回调：检测送墓后怪兽区是否有空位且手卡·卡组存在可特殊召唤的「漆黑之魔王 LV6」
function c85313220.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测时因自身会作为代价送墓腾出1个格子，故检查可用怪兽区域空位大于 -1
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 发动检测时确认自己手卡或卡组存在至少1只满足条件的「漆黑之魔王 LV6」
		and Duel.IsExistingMatchingCard(c85313220.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置当前连锁的操作信息：将从自己手卡或卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- e3 的 Operation 回调：从手卡·卡组选1只「漆黑之魔王 LV6」无视召唤条件和苏生限制特殊召唤并标记完成正规召唤手续
function c85313220.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时检查自己怪兽区域是否有空位，若无则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向己方玩家发送选择提示「请选择要特殊召唤的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡或卡组选择1只满足条件的「漆黑之魔王 LV6」
	local g=Duel.SelectMatchingCard(tp,c85313220.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		-- 以 SUMMON_VALUE_LV 方式无视召唤条件与苏生限制将选中的怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,SUMMON_VALUE_LV,tp,tp,true,true,POS_FACEUP)
		tc:CompleteProcedure()
	end
end
