--DDエクストラ・サーベイヤー
-- 效果：
-- ←4 【灵摆】 4→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：对方场上的表侧表示的怪兽卡被战斗·效果破坏的场合，以自己场上1只「DDD」怪兽为对象才能发动。自己的灵摆区域2张卡除外，这个回合，作为对象的怪兽在同1次的战斗阶段中可以作2次攻击。
-- 【怪兽效果】
-- 这个卡名的①②的怪兽效果1回合各能使用1次。
-- ①：把这张卡从手卡丢弃才能发动。从自己的额外卡组（表侧）把「DD 额外测量员」以外的1只「DD」灵摆怪兽加入手卡。
-- ②：这张卡被除外的场合才能发动。把对方的额外卡组的表侧的灵摆怪兽数量的卡从对方卡组上面除外。那之后，可以让自己场上1只「DD」怪兽的攻击力上升这个效果除外的卡数量×200。
local s,id,o=GetID()
-- 注册灵摆怪兽「DD 额外测量员」的灵摆属性及3个效果：e1为灵摆效果（对方怪兽被破坏时除外自己灵摆区2卡使1只「DDD」可攻击2次）；e2为怪兽①效果（丢弃自身回收额外表侧「DD」灵摆怪兽）；e3为怪兽②效果（自身被除外时除外对方卡组顶并可选提升1只「DD」攻击力）。
function s.initial_effect(c)
	-- 为本卡添加灵摆怪兽属性（灵摆召唤与灵摆卡的发动）。
	aux.EnablePendulumAttribute(c)
	-- ①：对方场上的表侧表示的怪兽卡被战斗·效果破坏的场合，以自己场上1只「DDD」怪兽为对象才能发动。自己的灵摆区域2张卡除外，这个回合，作为对象的怪兽在同1次的战斗阶段中可以作2次攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"2次攻击"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_DESTROYED)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.dacon)
	e1:SetTarget(s.datg)
	e1:SetOperation(s.daop)
	c:RegisterEffect(e1)
	-- ①：把这张卡从手卡丢弃才能发动。从自己的额外卡组（表侧）把「DD 额外测量员」以外的1只「DD」灵摆怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"灵摆怪兽加入手卡"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.thcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- ②：这张卡被除外的场合才能发动。把对方的额外卡组的表侧的灵摆怪兽数量的卡从对方卡组上面除外。那之后，可以让自己场上1只「DD」怪兽的攻击力上升这个效果除外的卡数量×200。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_REMOVE)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+o*2)
	e3:SetTarget(s.rmtg)
	e3:SetOperation(s.rmop)
	c:RegisterEffect(e3)
end
-- 定义灵摆效果触发条件过滤函数：卡此前为表侧、由对方控制、原本类型为怪兽、位于场上，且因战斗或效果被破坏。
function s.sfilter(c,tp)
	return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(1-tp)
		and bit.band(c:GetOriginalType(),TYPE_MONSTER)~=0
		and c:IsReason(REASON_BATTLE+REASON_EFFECT) and c:IsPreviousLocation(LOCATION_ONFIELD)
end
-- 定义灵摆效果的发动条件函数：存在满足sfilter的被破坏卡、不包含本卡自身、处于可进入/正在战斗阶段且为自己回合。
function s.dacon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.sfilter,1,nil,tp) and not eg:IsContains(e:GetHandler())
		-- 检查当前是否处于可进行战斗阶段的时机（aux.bpcon）且为自己回合。
		and aux.bpcon(e,tp,eg,ep,ev,re,r,rp) and Duel.IsTurnPlayer(tp)
end
-- 定义灵摆效果的对象过滤函数：自己场上表侧表示、字段为「DDD」（0x10af）且尚未拥有额外攻击效果的怪兽。
function s.dafilter(c)
	return c:IsFaceup() and c:IsSetCard(0x10af) and not c:IsHasEffect(EFFECT_EXTRA_ATTACK)
end
-- 定义灵摆效果的target函数：校验转对象合法性，确认自己灵摆区有2张可除外的卡且自己怪兽区存在符合dafilter的「DDD」怪兽。
function s.datg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.dafilter(chkc) end
	-- 检查自己灵摆区是否存在至少2张可以除外的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_PZONE,0,2,nil)
		-- 检查自己怪兽区是否存在至少1只满足dafilter且可成为对象的怪兽。
		and Duel.IsExistingTarget(s.dafilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己发送选择提示：请选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从自己怪兽区选择1只满足dafilter的「DDD」怪兽作为对象。
	Duel.SelectTarget(tp,s.dafilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置操作信息：预计从自己灵摆区除外2张卡。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,tp,LOCATION_PZONE)
end
-- 定义灵摆效果的处理函数：确认灵摆区有2张可除外的卡并选择除外，若2张均成功进入除外区且对象怪兽仍与效果相关，则赋予其本回合可额外攻击1次的效果。
function s.daop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认自己灵摆区存在至少2张可除外的卡，否则中断处理。
	if not Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_PZONE,0,2,nil) then return end
	-- 向自己发送选择提示：请选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己灵摆区选择2张可以除外的卡放入卡片组rg。
	local rg=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_PZONE,0,2,2,nil)
	-- 获取发动时指定的第1个对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	-- 将灵摆区2张卡表侧除外，并确认实际进入除外区（LOCATION_REMOVED）的数量恰好为2。
	if rg:GetCount()>0 and Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)~=0 and rg:FilterCount(Card.IsLocation,nil,LOCATION_REMOVED)==2
		and tc:IsRelateToEffect(e) then
		-- 这个回合，作为对象的怪兽在同1次的战斗阶段中可以作2次攻击。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 定义怪兽①效果的发动代价函数：检查本卡可丢弃，并将其从手卡丢弃送去墓地。
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDiscardable() end
	-- 以代价与丢弃原因将本卡从手卡送去墓地。
	Duel.SendtoGrave(c,REASON_COST+REASON_DISCARD)
end
-- [真实脚本缺陷/人工审校发现] 定义怪兽①效果的检索过滤函数（检查表侧「DD」灵摆怪兽且可加入手卡），但漏写了not c:IsCode(id)条件！违背卡文「把「DD 额外测量员」以外的1只「DD」灵摆怪兽加入手卡」，会导致可以错误将额外卡组表侧的同名「DD 额外测量员」自身加入手卡。
function s.thfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0xaf) and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand()
end
-- 定义怪兽①效果的target函数：检查自己额外卡组存在符合thfilter的卡并设置加入手卡操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己额外卡组是否存在至少1张满足thfilter的卡（受第85行漏写not c:IsCode(id)影响）。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 设置操作信息：预计从自己额外卡组把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_EXTRA)
end
-- 定义怪兽①效果的处理函数：从自己额外卡组选择1张符合条件的灵摆怪兽加入手卡并给对方确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己额外卡组选择1张满足thfilter的卡加入卡片组g。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	if #g>0 then
		-- 将选中的卡g以效果原因加入持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡g展示给对方确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 定义怪兽②效果的target函数：统计对方额外卡组表侧灵摆怪兽数量ct，检查ct>0且对方卡组顶ct张卡均可被除外。
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 统计对方额外卡组（LOCATION_EXTRA）中表侧灵摆怪兽的数量ct。
	local ct=Duel.GetMatchingGroupCount(aux.AND(Card.IsFaceup,Card.IsType),tp,0,LOCATION_EXTRA,nil,TYPE_PENDULUM)
	-- 获取对方卡组最上方的ct张卡放入卡片组tg。
	local tg=Duel.GetDecktopGroup(1-tp,ct)
	if chk==0 then return ct>0
		and tg:FilterCount(Card.IsAbleToRemove,nil)==ct end
	-- 设置操作信息：预计从对方卡组除外ct张卡。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,ct,1-tp,LOCATION_DECK)
end
-- 定义怪兽②效果的攻击力上升对象过滤函数：自己场上表侧表示的「DD」（0xaf）怪兽。
function s.atkfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xaf)
end
-- 定义怪兽②效果的处理函数：统计数量并从对方卡组顶除外对应张数，那之后可选让自己场上1只「DD」怪兽攻击力上升除外数量×200（注意第111行误写为LOCATION_REMOVED，且第128行存在YGO334问题）。
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- [真实脚本缺陷/人工审校发现] 严重区域错误！本行统计对方表侧灵摆怪兽数量时误写成了LOCATION_REMOVED（对方除外区），而卡文原文与同脚本rmtg第101行都是LOCATION_EXTRA（对方额外卡组）！会导致效果处理时按对方除外区而非对方额外卡组表侧灵摆怪兽数量除外对方卡组顶，数值完全错误。应改为LOCATION_EXTRA。
	local ct=Duel.GetMatchingGroupCount(aux.AND(Card.IsFaceup,Card.IsType),tp,0,LOCATION_REMOVED,nil,TYPE_PENDULUM)
	if ct==0 then return end
	-- 获取对方卡组最上方的ct张卡放入卡片组tg。
	local tg=Duel.GetDecktopGroup(1-tp,ct)
	-- 禁止紧接着的除外操作触发洗切卡组检查。
	Duel.DisableShuffleCheck()
	-- 将对方卡组顶tg表侧除外，并记录实际除外的数量atk。
	local atk=Duel.Remove(tg,POS_FACEUP,REASON_EFFECT)
	-- 若实际除外数量大于0且自己怪兽区存在符合atkfilter的「DD」怪兽，则继续询问是否上升攻击力。
	if atk>0 and Duel.IsExistingMatchingCard(s.atkfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 弹窗询问自己是否让「DD」怪兽上升攻击力。
		and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then  --"是否让「DD」怪兽上升攻击力？"
		-- 向自己发送选择提示：请选择表侧表示的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		-- 从自己怪兽区选择1只满足atkfilter的「DD」怪兽。
		local sg=Duel.SelectMatchingCard(tp,s.atkfilter,tp,LOCATION_MZONE,0,1,1,nil)
		local sc=sg:GetFirst()
		if sc then
			-- 对被除外的卡组顶卡片组tg播放选定高亮动画。
			Duel.HintSelection(tg)
			-- 中断当前效果，使之后的攻击力上升与前面的除外视为不同时处理。
			Duel.BreakEffect()
			-- 那之后，可以让自己场上1只「DD」怪兽的攻击力上升这个效果除外的卡数量×200。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(atk*200)
			-- [真实脚本缺陷/YGO334] 该EFFECT_UPDATE_ATTACK效果的owner为e:GetHandler()（本卡），但注册在异卡目标sc（选中的「DD」怪兽）上。经核查ocgcore/effect.cpp第629-636行，当owner ~= handler时引擎会强行执行reset_level &= ~RESET_DISABLE将RESET_DISABLE剥离，因此RESET_DISABLE在sc为其他怪兽时完全失效（不会随sc效果无效而重置）。应改为e1:SetReset(RESET_EVENT+RESETS_STANDARD)。
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			sc:RegisterEffect(e1)
		end
	end
end
