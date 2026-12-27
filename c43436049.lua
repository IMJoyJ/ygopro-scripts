--ジャンク・ブレイカー
-- 效果：
-- ①：这张卡召唤成功的回合的自己主要阶段，把这张卡解放才能发动。场上的全部表侧表示怪兽的效果直到回合结束时无效。
function c43436049.initial_effect(c)
	-- 注册通常召唤成功时的不入连锁持续效果，用于为这张卡登记“本回合召唤成功”的标识（对应①效果的发动前提）
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetOperation(c43436049.sumsuc)
	c:RegisterEffect(e1)
	-- ①：这张卡召唤成功的回合的自己主要阶段，把这张卡解放才能发动。场上的全部表侧表示怪兽的效果直到回合结束时无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(43436049,0))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c43436049.condition)
	e2:SetCost(c43436049.cost)
	e2:SetTarget(c43436049.target)
	e2:SetOperation(c43436049.operation)
	c:RegisterEffect(e2)
end
-- 在通常召唤成功时为自身注册标识效果43436049，直至离场/变为里侧等（RESET_EVENT+0x1ec0000）或回合结束时重置
function c43436049.sumsuc(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(43436049,RESET_EVENT+0x1ec0000+RESET_PHASE+PHASE_END,0,1)
end
-- 发动条件：检查自身是否带有43436049标识效果（即本回合通常召唤成功）
function c43436049.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(43436049)>0
end
-- 发动代价：检查自身是否可解放并作为代价（REASON_COST）将自身解放
function c43436049.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 以代价原因（REASON_COST）解放这张卡
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 效果目标函数：检查除自身外场上是否存在至少1只表侧表示且未被无效的效果怪兽，并登记无效化操作信息
function c43436049.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认场上（排除自身）至少存在1只满足aux.NegateMonsterFilter的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NegateMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
	-- 获取场上（排除自身）全部满足aux.NegateMonsterFilter的怪兽组
	local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,e:GetHandler())
	-- 设置当前连锁的无效化操作信息，目标为这些怪兽组g
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,g:GetCount(),0,0)
end
-- 效果处理函数：获取场上全部表侧表示且未被无效的效果怪兽，逐一附加直到回合结束时无效的EFFECT_DISABLE与EFFECT_DISABLE_EFFECT效果
function c43436049.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取场上全部满足aux.NegateMonsterFilter的怪兽组（此时自身已作为代价解放不在场上）
	local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	local tc=g:GetFirst()
	while tc do
		-- 为目标怪兽tc注册EFFECT_DISABLE效果，使其怪兽效果无效至回合结束（离场/里侧等重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 为目标怪兽tc注册EFFECT_DISABLE_EFFECT效果，使其发动的效果无效至回合结束（离场/里侧等重置）；【脚本缺陷】缺少e2:SetValue(RESET_TURN_SET)
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 设置e2效果代码为EFFECT_DISABLE_EFFECT。【真实脚本缺陷 YGO307】缺少e2:SetValue(RESET_TURN_SET)。经查D:\Git\ygopro\ocgcore\processor.cpp（第2067行、4115行），引擎在生成EFFECT_DISABLE_CHAIN时使用deffect->get_value()作为附加reset标记；未设SetValue(RESET_TURN_SET)时get_value()为0，导致目标怪兽发动效果后若被变为里侧表示，派生的EFFECT_DISABLE_CHAIN不会随RESET_TURN_SET正确重置，可能错误地继续无效该效果。正确思路：补充e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
