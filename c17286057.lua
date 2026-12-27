--ヘリオス・トリス・メギストス
-- 效果：
-- 这张卡可以用自己场上的1只「双子太阳 赫利俄斯」作为祭品特殊召唤。这张卡的攻击力·守备力为从游戏中除外的怪兽卡数量×300的数值。这张卡被战斗破坏送去墓地的场合，结束阶段时攻击力·守备力上升500并特殊召唤。对方场上有怪兽存在的场合，只有1次可以继续进行攻击。
function c17286057.initial_effect(c)
	-- 这张卡可以用自己场上的1只「双子太阳 赫利俄斯」作为祭品特殊召唤。（不入连锁的特殊召唤规则）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c17286057.hspcon)
	e1:SetTarget(c17286057.hsptg)
	e1:SetOperation(c17286057.hspop)
	c:RegisterEffect(e1)
	-- 这张卡的攻击力·守备力为从游戏中除外的怪兽卡数量×300的数值。（同时克隆应用到守备力 e3）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_SET_ATTACK)
	e2:SetValue(c17286057.value)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_SET_DEFENSE)
	c:RegisterEffect(e3)
	-- 这张卡被战斗破坏送去墓地的场合，结束阶段时攻击力·守备力上升500并特殊召唤。（注意：spop 内 e1/e2 缺少 RESET_DISABLE，见 id 25 说明）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(17286057,0))  --"特殊召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1)
	e4:SetCondition(c17286057.spcon)
	e4:SetTarget(c17286057.sptg)
	e4:SetOperation(c17286057.spop)
	c:RegisterEffect(e4)
	-- 对方场上有怪兽存在的场合，只有1次可以继续进行攻击。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_EXTRA_ATTACK)
	e5:SetValue(1)
	e5:SetCondition(c17286057.atcon)
	c:RegisterEffect(e5)
end
-- 特殊召唤手续的祭品过滤函数：卡名为「双子太阳 赫利俄斯」（80887952）、解放后自己怪兽区有空位，且在自己场上或表侧表示
function c17286057.hspfilter(c,tp)
	return c:IsCode(80887952)
		-- 检查解放该怪兽后自己怪兽区至少有1个空位，且满足自己控制或表侧表示
		and Duel.GetMZoneCount(tp,c)>0 and (c:IsControler(tp) or c:IsFaceup())
end
-- 特殊召唤手续的条件函数：判断手卡中的这张卡能否解放指定怪兽进行特殊召唤
function c17286057.hspcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查是否存在可作为特殊召唤解放对象的「双子太阳 赫利俄斯」
	return Duel.CheckReleaseGroupEx(tp,c17286057.hspfilter,1,REASON_SPSUMMON,false,nil,tp)
end
-- 特殊召唤手续的选材目标函数：从可解放怪兽中筛选并让玩家选择1只作为祭品
function c17286057.hsptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己场上非上级召唤的可解放卡片组，并按 hspfilter 过滤
	local g=Duel.GetReleaseGroup(tp,false,REASON_SPSUMMON):Filter(c17286057.hspfilter,nil,tp)
	-- 向操作玩家发出提示：请选择要解放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 特殊召唤手续的处理函数：将选中的祭品解放以完成特殊召唤
function c17286057.hspop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤原因解放选中的「双子太阳 赫利俄斯」
	Duel.Release(g,REASON_SPSUMMON)
end
-- 攻守数值计算过滤函数：表侧除外（里侧除外不计入）的怪兽卡
function c17286057.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER)
end
-- 永续效果攻守计算函数：统计双方除外区表侧怪兽数量并乘以 300
function c17286057.value(e,c)
	-- 计算双方除外区中表侧表示怪兽卡的总数乘以 300
	return Duel.GetMatchingGroupCount(c17286057.filter,0,LOCATION_REMOVED,LOCATION_REMOVED,nil)*300
end
-- 结束阶段特殊召唤效果的发动条件函数：确认这张卡是本回合因战斗破坏送去墓地的
function c17286057.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断这张卡的送墓原因为战斗破坏，且送墓发生的回合 ID 等于当前回合数
	return e:GetHandler():IsReason(REASON_BATTLE) and e:GetHandler():GetTurnID()==Duel.GetTurnCount()
end
-- 结束阶段特殊召唤效果的目标函数：检测自己怪兽区有空位且自身可被特殊召唤，并设置操作信息
function c17286057.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测自己怪兽区是否仍有空位（配合下一行检查自身能否特殊召唤）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁包含“将自身特殊召唤”的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 结束阶段特殊召唤效果的处理函数：若与效果有关联则以表侧特殊召唤自身，并赋予攻击力·守备力各上升 500 的效果（存在缺少 RESET_DISABLE 的缺陷，见 id 25）
function c17286057.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认此卡仍与效果有关联，并以表侧表示执行分步特殊召唤
	if c:IsRelateToEffect(e) and Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP) then
		-- 结束阶段时攻击力·守备力上升500并特殊召唤。（e1 为攻击力上升 500，e2 克隆自 e1 为守备力上升 500；缺少 RESET_DISABLE，见 id 25）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(500)
		-- 【真实缺陷/YGO401】此效果为仅作用于自身的攻守上升效果（与官方 FAQ 18191 列举的「ドル・ドラ」同类），且 e2 通过 Clone 复制了该 SetReset。虽然未设 EFFECT_FLAG_CANNOT_DISABLE 而在被无效期间会暂失加成，但缺少 RESET_DISABLE 会导致「无限泡影」「效果遮蒙者」结束或「技能抽取」离场时，ocgcore（card.cpp:1750 / field.cpp:2066）不会永久重置 e1/e2，使攻守 +500 错误回弹；应补充为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		c:RegisterEffect(e2)
	end
	-- 完成分步特殊召唤流程（触发召唤成功与效果启用/无效判定）
	Duel.SpecialSummonComplete()
end
-- 追加攻击永续效果的条件函数：检查对方怪兽区是否存在怪兽
function c17286057.atcon(e)
	-- 判断对方场上怪兽数量是否大于 0
	return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),0,LOCATION_MZONE)>0
end
