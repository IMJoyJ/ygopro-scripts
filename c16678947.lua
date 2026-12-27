--カース・サイキック
-- 效果：
-- 自己场上表侧表示存在的念动力族怪兽被对方怪兽的攻击破坏送去墓地时才能发动。那个时候进行攻击的1只对方怪兽破坏，给与对方基本分破坏的自己的念动力族怪兽等级×300的数值的伤害。
function c16678947.initial_effect(c)
	-- 自己场上表侧表示存在的念动力族怪兽被对方怪兽的攻击破坏送去墓地时才能发动。那个时候进行攻击的1只对方怪兽破坏，给与对方基本分破坏的自己的念动力族怪兽等级×300的数值的伤害。【脚本缺陷/YGO402】：e1:SetCategory 仅设置了 CATEGORY_DESTROY，漏写了 +CATEGORY_DAMAGE（与后续 SetOperationInfo 和 Duel.Damage 不一致），会导致依赖 IsHasCategory(CATEGORY_DAMAGE) 的连锁/检索引擎判定漏判。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_BATTLE_DESTROYED)
	e1:SetCondition(c16678947.condition)
	e1:SetTarget(c16678947.target)
	e1:SetOperation(c16678947.activate)
	c:RegisterEffect(e1)
end
-- 检查发动条件：被战破的卡是原控制者为自己的念动力族怪兽、战斗前为表侧表示且现在在墓地，且与该卡战斗的对方怪兽仍与战斗关联并是攻击怪兽
function c16678947.condition(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	local bc=tc:GetBattleTarget()
	return tc:IsPreviousControler(tp) and tc:IsLocation(LOCATION_GRAVE) and tc:IsRace(RACE_PSYCHO)
		and bit.band(tc:GetBattlePosition(),POS_FACEUP)~=0
		-- 检查攻击方对方怪兽与本次战斗关联、当前在对方场上，且确为本次攻击怪兽
		and bc:IsRelateToBattle() and bc:IsControler(1-tp) and bc==Duel.GetAttacker()
end
-- 发动时处理：取攻击方对方怪兽为对象，记录被破坏念动力族怪兽的等级，并登记破坏与伤害操作信息
function c16678947.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	local tc=eg:GetFirst()
	-- 获取此次战斗进行攻击的怪兽
	local bc=Duel.GetAttacker()
	if chk==0 then return bc:IsCanBeEffectTarget(e) end
	local lv=tc:GetLevel()
	e:SetLabel(lv)
	-- 将攻击方对方怪兽设置为当前连锁的处理对象
	Duel.SetTargetCard(bc)
	-- 设置当前连锁的破坏操作信息（对象为攻击方怪兽，数量1）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,bc,1,0,0)
	if lv~=0 then
		-- 设置当前连锁的伤害操作信息（给与对方玩家等级×300点效果伤害）
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,lv*300)
	end
end
-- 效果处理：若对象怪兽仍与本效果关联且将其效果破坏成功，则给与对方记录等级×300点效果伤害
function c16678947.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象卡（攻击方对方怪兽）
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡是否仍与本效果关联，并尝试以效果破坏该卡且确认实际破坏成功
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0 then
		-- 给与对方玩家所记录的念动力族怪兽等级×300点效果伤害。【脚本缺陷/YGO402】：对应效果 e1 的 SetCategory 未包含 CATEGORY_DAMAGE，虽然此处和 SetOperationInfo 都处理了效果伤害，但缺少该分类会导致依赖 IsHasCategory(CATEGORY_DAMAGE) 的效果漏判，应补为 CATEGORY_DESTROY+CATEGORY_DAMAGE。
		Duel.Damage(1-tp,e:GetLabel()*300,REASON_EFFECT)
	end
end
