--セイヴァー・スター・ドラゴン
-- 效果：
-- 「救世龙」＋「星尘龙」＋调整以外的怪兽1只
-- 对方把魔法·陷阱·效果怪兽的效果发动时，可以通过把这张卡解放来让那个发动无效，对方场上的卡全部破坏。1回合1次，可以选择对方场上表侧表示存在的1只怪兽，那个效果直到结束阶段时无效。此外，这个效果无效的怪兽记述的效果在这个回合可以作为这张卡的效果只有1次发动。结束阶段时，这张卡回到额外卡组，选择自己墓地1只「星尘龙」特殊召唤。
function c7841112.initial_effect(c)
	-- 为「救世星龙」声明特定同调素材卡名列表：「救世龙」（21159309）与「星尘龙」（44508094）。
	aux.AddMaterialCodeList(c,21159309,44508094)
	-- 注册同调召唤手续：「救世龙」＋「星尘龙」＋调整以外的怪兽1只。
	aux.AddSynchroMixProcedure(c,c7841112.mfilter1,c7841112.mfilter2,nil,aux.NonTuner(nil),1,1)
	c:EnableReviveLimit()
	-- 对方把魔法·陷阱·效果怪兽的效果发动时，可以通过把这张卡解放来让那个发动无效，对方场上的卡全部破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(7841112,0))  --"发动无效，对方场上的卡全部破坏"
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c7841112.negcon)
	e2:SetCost(c7841112.negcost)
	e2:SetTarget(c7841112.negtg)
	e2:SetOperation(c7841112.negop)
	c:RegisterEffect(e2)
	-- 1回合1次，可以选择对方场上表侧表示存在的1只怪兽，那个效果直到结束阶段时无效。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(7841112,1))  --"效果无效化"
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTarget(c7841112.distg)
	e3:SetOperation(c7841112.disop)
	c:RegisterEffect(e3)
	-- 此外，这个效果无效的怪兽记述的效果在这个回合可以作为这张卡的效果只有1次发动。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_MZONE)
	e4:SetOperation(c7841112.alop)
	c:RegisterEffect(e4)
	-- 结束阶段时，这张卡回到额外卡组，选择自己墓地1只「星尘龙」特殊召唤。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(7841112,2))  --"返回额外卡组"
	e5:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_FIELD)
	e5:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON)
	e5:SetRange(LOCATION_MZONE)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e5:SetCountLimit(1)
	e5:SetCode(EVENT_PHASE+PHASE_END)
	e5:SetTarget(c7841112.sptg)
	e5:SetOperation(c7841112.spop)
	c:RegisterEffect(e5)
end
c7841112.material_type=TYPE_SYNCHRO
-- 同调素材过滤1：匹配「救世龙」（21159309）。
function c7841112.mfilter1(c)
	return c:IsCode(21159309)
end
-- 同调素材过滤2：匹配「星尘龙」（44508094），并确保两只指定素材中至少有1只为调整怪兽。
function c7841112.mfilter2(c,syncard,c1)
	return c:IsCode(44508094) and (c:IsTuner(syncard) or c1:IsTuner(syncard))
end
-- 无效破坏效果的发动条件：自身未处于战斗破坏确定状态，对方发动效果且该连锁的发动可以被无效。
function c7841112.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认这张卡未被战斗破坏、当前连锁由对方发动且该连锁可以被无效。
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and ep~=tp and Duel.IsChainNegatable(ev)
end
-- 无效破坏效果的代价：校验并解放自身。
function c7841112.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 以代价原因解放这张卡。
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 无效破坏效果的校验与操作信息登记：登记连锁发动无效与破坏对方场上全部卡片的操作信息。
function c7841112.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁操作信息：使引起连锁的效果卡片 eg 的发动无效（CATEGORY_NEGATE）。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	-- 获取对方场上全部的卡片组。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	-- 设置连锁操作信息：破坏对方场上当前数量的全部卡（CATEGORY_DESTROY）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 无效破坏效果的处理：使对方发动无效，然后破坏对方场上的全部卡。
function c7841112.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 【缺陷/YGO310】Duel.NegateActivation(ev) 返回值被丢弃后仍无条件执行后续破坏对方场上全部卡；若对方的发动无法被无效（返回 false），按裁定不应继续破坏。正确写法：if Duel.NegateActivation(ev) then ... end。
	Duel.NegateActivation(ev)
	-- 获取当前对方场上的全部卡片组。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	-- 以效果原因破坏对方场上的全部卡。
	Duel.Destroy(g,REASON_EFFECT)
end
-- 效果无效与复制效果的发动校验及取对象：选择对方怪兽区1只表侧表示且未被无效的效果怪兽作为对象。
function c7841112.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验：确认转移后的对象仍位于对方怪兽区且符合表侧未被无效的效果怪兽条件。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and aux.NegateMonsterFilter(chkc) end
	-- 发动前校验对方怪兽区是否存在至少1只可被无效的表侧表示效果怪兽。
	if chk==0 then return Duel.IsExistingTarget(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择要无效的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让玩家选择对方怪兽区1只满足条件的怪兽作为对象。
	local g=Duel.SelectTarget(tp,aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置连锁操作信息：使对象怪兽效果无效（CATEGORY_DISABLE）。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- 效果无效与复制效果的处理：若对象怪兽仍为表侧表示且与本效果关联，则使其效果直到结束阶段无效，并复制其记述的效果。
function c7841112.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果选取的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 那个效果直到结束阶段时无效（注册 EFFECT_DISABLE）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 那个效果直到结束阶段时无效（注册 EFFECT_DISABLE_EFFECT）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【缺陷/YGO307】单卡无效化效果 e2 (EFFECT_DISABLE_EFFECT) 缺少 e2:SetValue(RESET_TURN_SET)；ocgcore 在 processor.cpp 生成 EFFECT_DISABLE_CHAIN 时直接读取 deffect->get_value() 作为 reset_flag，缺少该值将导致目标怪兽在连锁中变为里侧表示时无效状态无法正确重置。应补充 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		-- 调用救世星龙专用 API，将对象怪兽 tc 记述的效果复制给这张卡 c。
		Duel.MajesticCopy(c,tc)
	end
end
-- 限制复制效果发动次数：监听连锁发动，若发动的是由这张卡复制获得的非固有效果（不含 EFFECT_FLAG_INITIAL），则注册直到结束阶段的发动限制。
function c7841112.alop(e,tp,eg,ep,ev,re,r,rp)
	if re:GetOwner()==e:GetOwner() and not re:IsHasProperty(EFFECT_FLAG_INITIAL) then
		-- 此外，这个效果无效的怪兽记述的效果在这个回合可以作为这张卡的效果只有1次发动（通过注册 EFFECT_CANNOT_ACTIVATE 阻止再次发动复制效果）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EFFECT_CANNOT_ACTIVATE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetTargetRange(1,1)
		e1:SetValue(c7841112.aclimit)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e:GetHandler():RegisterEffect(e1)
	end
end
-- 发动限制判定函数：禁止再次发动 owner 为这张卡且不含 EFFECT_FLAG_INITIAL 的复制效果。
function c7841112.aclimit(e,re,tp)
	return re:GetOwner()==e:GetOwner() and not re:IsHasProperty(EFFECT_FLAG_INITIAL)
end
-- 过滤自己墓地中卡号为 44508094（「星尘龙」）且可以被特殊召唤的怪兽。
function c7841112.spfilter(c,e,tp)
	return c:IsCode(44508094) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 结束阶段强制效果的发动校验与取对象：以自己墓地1只「星尘龙」为对象，登记自身回额外卡组与特召「星尘龙」的操作信息。
function c7841112.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c7841112.spfilter(chkc,e,tp) end
	if chk==0 then return true end
	-- 提示玩家选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家选择自己墓地1只满足条件的「星尘龙」作为对象。
	local g=Duel.SelectTarget(tp,c7841112.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置连锁操作信息：将这张卡返回额外卡组（CATEGORY_TOEXTRA）。
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,e:GetHandler(),1,0,0)
	-- 设置连锁操作信息：特殊召唤对象「星尘龙」（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 结束阶段强制效果的处理：若这张卡仍与效果关联且为额外卡组怪兽，将其返回额外卡组确认已进入额外卡组后，特殊召唤对象「星尘龙」。
function c7841112.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取结束阶段效果选取的墓地「星尘龙」对象。
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	-- 检查自身与效果关联、属于额外卡组怪兽，并以效果原因将其返回额外卡组。
	if c:IsRelateToEffect(e) and c:IsExtraDeckMonster() and Duel.SendtoDeck(c,nil,SEQ_DECKTOP,REASON_EFFECT)~=0
		and c:IsLocation(LOCATION_EXTRA) and tc and tc:IsRelateToEffect(e) then
		-- 以表侧表示特殊召唤对象「星尘龙」。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
