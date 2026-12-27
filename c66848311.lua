--終わりなき灰滅
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这个卡名的②的效果1回合只能使用1次。
-- ①：作为这张卡的发动时的效果处理，可以从自己墓地把1只「灰灭」怪兽或「灭亡龙 威多释」加入手卡。
-- ②：以原本持有者是自己的对方场上1只表侧表示怪兽为对象才能发动。得到那只怪兽的控制权。那之后，可以让对方场上的全部表侧表示怪兽的攻击力直到回合结束时下降作为对象的怪兽的原本攻击力数值。
local s,id,o=GetID()
-- 注册卡片的两个效果：e1为卡的发动时效果（可选墓地回收），e2为场上的诱发即时效果（取对象夺取控制权并可选降低对方全场攻击力）
function s.initial_effect(c)
	-- ①：作为这张卡的发动时的效果处理，可以从自己墓地把1只「灰灭」怪兽或「灭亡龙 威多释」加入手卡。（脚本缺陷：e1缺少SetTarget/SetOperationInfo且结算漏用aux.NecroValleyFilter，王家长眠之谷适用下无法被正确无效/拦截，见第31行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：以原本持有者是自己的对方场上1只表侧表示怪兽为对象才能发动。得到那只怪兽的控制权。那之后，可以让对方场上的全部表侧表示怪兽的攻击力直到回合结束时下降作为对象的怪兽的原本攻击力数值。（脚本缺陷：e2漏设SetCategory(CATEGORY_CONTROL)，见第51行说明）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"获得控制权"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.contrtg)
	e2:SetOperation(s.controp)
	c:RegisterEffect(e2)
end
-- ①效果的过滤函数：筛选「灭亡龙 威多释」（78783557）或「灰灭」怪兽（字段0x1ad）且能加入手卡的卡
function s.thfilter(c)
	return (c:IsCode(78783557) or c:IsSetCard(0x1ad) and c:IsType(TYPE_MONSTER)) and c:IsAbleToHand()
end
-- ①效果的处理函数：若自己墓地存在满足条件的卡且玩家选择适用，则选1张加入手卡并向对方确认（缺少王谷防无效校验）
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实脚本缺陷 / YGO384】从自己墓地获取满足s.thfilter条件的卡片组。e1既未注册SetTarget及触发王谷disop自动无效所需的SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)，结算时也未用aux.NecroValleyFilter(s.thfilter)包装过滤函数，导致「王家长眠之谷」适用时玩家仍能从墓地回收卡片。应补充SetTarget设置OperationInfo，并用aux.NecroValleyFilter(s.thfilter)过滤（或NecroValleyNegateCheck校验）。
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_GRAVE,0,nil)
	-- 若墓地存在可回收卡，询问玩家tp是否执行从墓地加入手卡的处理
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then  --"是否从墓地加入手卡？"
		-- 向操作者tp发送选择提示“请选择要加入手牌的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将选中的卡片组sg用效果加入手卡
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
		-- 向对方玩家1-tp展示加入手卡的卡片sg
		Duel.ConfirmCards(1-tp,sg)
	end
end
-- ②效果的过滤函数：筛选原本持有者是tp且能转移控制权的怪兽。【潜在脚本缺陷】卡片原文要求「表侧表示怪兽」，但此处漏写c:IsFaceup()判定，可能导致误选里侧表示怪兽作为对象。
function s.contrfilter(c,tp)
	return c:GetOwner()==tp and c:IsControlerCanBeChanged()
end
-- ②效果的目标函数：校验chkc对象转移及对方怪兽区域是否存在可夺取的自己原本持有怪兽，选中后设置CATEGORY_CONTROL操作信息
function s.contrtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.contrfilter(chkc,tp) end
	-- 检查对方怪兽区域是否存在至少1只原本持有者为tp且可成为对象转移控制权的怪兽
	if chk==0 then return Duel.IsExistingTarget(s.contrfilter,tp,0,LOCATION_MZONE,1,nil,tp) end
	-- 向操作者tp发送选择提示“请选择要改变控制权的怪兽”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 让操作者tp在对方怪兽区域选择1只满足contrfilter条件的怪兽作为对象
	local g=Duel.SelectTarget(tp,s.contrfilter,tp,0,LOCATION_MZONE,1,1,nil,tp)
	-- 设置操作信息：将对象怪兽g转移控制权（CATEGORY_CONTROL）
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
end
-- ②效果的处理函数：若对象仍有关联且为怪兽，获得其控制权；成功后若仍在怪兽区且对方场上有表侧怪兽，可选降低对方全部表侧怪兽的攻击力
function s.controp(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 【真实脚本缺陷 / YGO402】发动型效果e2的Operation调用了Duel.GetControl(tc,tp)，虽然s.contrtg里调用了SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)，但e2本身注册时漏调e2:SetCategory(CATEGORY_CONTROL)，导致检查效果Category标志（如IsHasCategory）的逻辑无法识别e2含有控制权变更分类。此外条件判断成功夺取控制权且tc仍在怪兽区、对方有表侧怪兽时询问是否降低攻击力。
	if tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) and Duel.GetControl(tc,tp)>0 and tc:IsLocation(LOCATION_MZONE) and Duel.GetMatchingGroupCount(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否降低攻击力？"
		-- 中断效果处理，使控制权转移与后续攻击力下降视为不同时处理
		Duel.BreakEffect()
		-- 获取对方怪兽区域当前全部表侧表示怪兽
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
		-- 遍历对方场上每一只表侧表示怪兽ac
		for ac in aux.Next(g) do
			-- 那之后，可以让对方场上的全部表侧表示怪兽的攻击力直到回合结束时下降作为对象的怪兽的原本攻击力数值。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			e1:SetValue(-tc:GetBaseAttack())
			ac:RegisterEffect(e1)
		end
	end
end
