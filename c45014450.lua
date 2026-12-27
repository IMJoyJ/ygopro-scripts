--覇王紫竜オッドアイズ・ヴェノム・ドラゴン
-- 效果：
-- ←1 【灵摆】 1→
-- ①：1回合1次，以自己场上1只融合怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时上升对方场上的怪兽数量×1000。
-- 【怪兽效果】
-- 「凶饿毒」怪兽＋「异色眼」怪兽
-- 这张卡用融合召唤以及灵摆召唤才能特殊召唤。
-- ①：1回合1次，以对方场上1只表侧表示怪兽为对象才能发动。直到结束阶段，这张卡的攻击力上升那只怪兽的攻击力数值，这张卡得到和那只怪兽相同的原本的卡名·效果。
-- ②：怪兽区域的这张卡被破坏的场合才能发动。选自己的灵摆区域1张卡特殊召唤，这张卡在自己的灵摆区域放置。
function c45014450.initial_effect(c)
	c:EnableReviveLimit()
	-- 为卡片添加灵摆怪兽属性（灵摆召唤等），传入 false 表示不自动注册从手卡作为魔法卡发动的灵摆效果
	aux.EnablePendulumAttribute(c,false)
	-- 设置融合召唤素材条件：需要「凶饿毒」怪兽（字段 0x1050）与「异色眼」怪兽（字段 0x99）各 1 只，允许使用融合素材代替怪兽
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x1050),aux.FilterBoolFunction(Card.IsFusionSetCard,0x99),true)
	-- 「凶饿毒」怪兽＋「异色眼」怪兽 这张卡用融合召唤以及灵摆召唤才能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(c45014450.splimit)
	c:RegisterEffect(e1)
	-- ←1 【灵摆】 1→ ①：1回合1次，以自己场上1只融合怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时上升对方场上的怪兽数量×1000。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(45014450,0))  --"融合怪兽攻击力上升"
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_PZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetTarget(c45014450.atktg)
	e2:SetOperation(c45014450.atkop)
	c:RegisterEffect(e2)
	-- 【怪兽效果】 ①：1回合1次，以对方场上1只表侧表示怪兽为对象才能发动。直到结束阶段，这张卡的攻击力上升那只怪兽的攻击力数值，这张卡得到和那只怪兽相同的原本的卡名·效果。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(45014450,1))  --"复制效果"
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCost(c45014450.copycost)
	e3:SetTarget(c45014450.copytg)
	e3:SetOperation(c45014450.copyop)
	c:RegisterEffect(e3)
	-- ②：怪兽区域的这张卡被破坏的场合才能发动。选自己的灵摆区域1张卡特殊召唤，这张卡在自己的灵摆区域放置。
	local e6=Effect.CreateEffect(c)
	e6:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e6:SetDescription(aux.Stringid(45014450,3))  --"灵摆区域卡特殊召唤"
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetCode(EVENT_DESTROYED)
	e6:SetProperty(EFFECT_FLAG_DELAY)
	e6:SetCondition(c45014450.pencon)
	e6:SetTarget(c45014450.pentg)
	e6:SetOperation(c45014450.penop)
	c:RegisterEffect(e6)
end
-- 限定特殊召唤方式为融合召唤或灵摆召唤
function c45014450.splimit(e,se,sp,st)
	return bit.band(st,SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION or bit.band(st,SUMMON_TYPE_PENDULUM)==SUMMON_TYPE_PENDULUM
end
-- 过滤条件：表侧表示的融合怪兽
function c45014450.atkfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_FUSION)
end
-- 灵摆效果①的发动检测与取对象处理：校验自己场上存在表侧表示融合怪兽且对方场上有怪兽，并选择 1 只自己场上的融合怪兽作为对象
function c45014450.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c45014450.atkfilter(chkc) end
	-- 发动条件检测：检查自己怪兽区是否存在满足条件的表侧表示融合怪兽可成为对象
	if chk==0 then return Duel.IsExistingTarget(c45014450.atkfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 发动条件检测：检查对方怪兽区是否至少有 1 只怪兽（保证攻击力上升数值大于 0）
		and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0 end
	-- 向玩家发出提示信息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己怪兽区选择 1 只表侧表示的融合怪兽作为该连锁的对象
	Duel.SelectTarget(tp,c45014450.atkfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 灵摆效果①的处理函数：若自身与对象仍有效且对方场上有怪兽，则令对象怪兽攻击力直到回合结束时上升对方怪兽数量×1000
function c45014450.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的第 1 个对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 统计对方怪兽区的怪兽数量
	local ct=Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)
	if c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e) and ct>0 then
		-- 那只怪兽的攻击力直到回合结束时上升对方场上的怪兽数量×1000。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(1000*ct)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 怪兽效果①的发动限制校验（以 FlagEffect 避免同一张卡在同一回合通过复制或重置后重复发动）：未注册标记时可发动，发动时写入持续到回合结束的标记
function c45014450.copycost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetFlagEffect(45014450)==0 end
	e:GetHandler():RegisterFlagEffect(45014450,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- 过滤条件：表侧表示且不是衍生物的怪兽
function c45014450.copyfilter(c)
	return c:IsFaceup() and not c:IsType(TYPE_TOKEN)
end
-- 怪兽效果①的发动检测与取对象处理：校验对方怪兽区存在可成为对象的非衍生物表侧表示怪兽，并选择 1 只作为对象
function c45014450.copytg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and c45014450.copyfilter(chkc) end
	-- 发动条件检测：检查对方怪兽区是否存在满足条件的非衍生物表侧表示怪兽可成为对象
	if chk==0 then return Duel.IsExistingTarget(c45014450.copyfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向玩家发出提示信息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从对方怪兽区选择 1 只非衍生物的表侧表示怪兽作为该连锁的对象
	Duel.SelectTarget(tp,c45014450.copyfilter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- 怪兽效果①的处理函数：复制对方对象怪兽的原本卡名与（非陷阱怪兽的）效果，并注册结束阶段清理效果，同时令自身攻击力上升该怪兽的当前攻击力（注：e2 缺少 RESET_DISABLE 见第 122 行诊断）
function c45014450.copyop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的第 1 个对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc and c:IsRelateToEffect(e) and c:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsFaceup() and not tc:IsType(TYPE_TOKEN) then
		local code=tc:GetOriginalCodeRule()
		-- 这张卡得到和那只怪兽相同的原本的卡名
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CHANGE_CODE)
		e1:SetValue(code)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		if not tc:IsType(TYPE_TRAPMONSTER) then
			local cid=c:CopyEffect(code,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,1)
			-- 直到结束阶段，……这张卡得到和那只怪兽相同的原本的卡名·效果。（注册结束阶段强制清理已复制卡名与效果的持续效果）
			local e3=Effect.CreateEffect(c)
			e3:SetDescription(aux.Stringid(45014450,2))  --"结束复制效果"
			e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e3:SetCode(EVENT_PHASE+PHASE_END)
			e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
			e3:SetCountLimit(1)
			e3:SetRange(LOCATION_MZONE)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			e3:SetLabelObject(e1)
			e3:SetLabel(cid)
			e3:SetOperation(c45014450.rstop)
			c:RegisterEffect(e3)
		end
		local atk=tc:GetAttack()
		-- 直到结束阶段，这张卡的攻击力上升那只怪兽的攻击力数值（注：e2 第 122 行缺失 RESET_DISABLE，存在真实裁定缺陷）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetValue(atk)
		-- 【真实缺陷 / YGO401】此处 e2 是怪兽自身发动效果仅作用于自身的攻击力变更效果（owner==handler==c），SetReset 未包含 RESET_DISABLE。依官方 FAQ 18191，自身效果赋予的自身攻守变化在怪兽效果被无效时应永久消失，不会在无效解除后恢复。ocgcore（field.cpp:2066）在怪兽获得 STATUS_DISABLED 时会调用 reset(RESET_DISABLE, RESET_EVENT)，因缺少该标志，若本回合内被技能抽取等效果无效后该无效效果又提前离场/解除（或结束阶段重置顺序边界），攻击力加成会错误回弹。正确做法：补充为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END。
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
	end
end
-- 结束阶段清理复制效果的回调函数：还原复制的效果与带 RESET_DISABLE 标记的附带效果，重置卡名改变效果 e1 并向双方提示
function c45014450.rstop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local cid=e:GetLabel()
	if cid~=0 then
		c:ResetEffect(cid,RESET_COPY)
		c:ResetEffect(RESET_DISABLE,RESET_EVENT)
	end
	local e1=e:GetLabelObject()
	e1:Reset()
	-- 选中自身播放提示动画，指示结束复制效果的对象
	Duel.HintSelection(Group.FromCards(c))
	-- 向对方提示「结束复制效果」的描述信息
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- 怪兽效果②的发动条件：自身被破坏前位于怪兽区，且当前为表侧表示（如表侧加入额外卡组、送去墓地或表侧除外）
function c45014450.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
-- 过滤条件：检查灵摆区域的卡是否可以按规则正常特殊召唤
function c45014450.penfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 怪兽效果②的发动检测：检查自己怪兽区是否有空位且自己灵摆区域存在可特殊召唤的卡，并设置特殊召唤操作信息
function c45014450.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查自己怪兽区是否至少有 1 个可用格子
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检测：检查自己灵摆区域是否存在至少 1 张可被正常特殊召唤的卡
		and Duel.IsExistingMatchingCard(c45014450.penfilter,tp,LOCATION_PZONE,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己灵摆区域特殊召唤 1 张卡
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_PZONE)
end
-- 怪兽效果②的处理函数：从自己灵摆区域选 1 张卡特殊召唤，成功后再将自身放置到自己的灵摆区域
function c45014450.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再校验：若自身已失去与效果的联系或自己怪兽区无空位则中止处理
	if not c:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
	-- 向玩家发出提示信息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己灵摆区域选择 1 张可特殊召唤的卡
	local g=Duel.SelectMatchingCard(tp,c45014450.penfilter,tp,LOCATION_PZONE,0,1,1,nil,e,tp)
	-- 若已选到卡且成功将其以表侧表示特殊召唤到自己场上，则继续执行后续放置自身的操作
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 将自身从当前位置以表侧表示放置到自己的灵摆区域并立即适用其灵摆效果（不视为魔法卡发动）
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
