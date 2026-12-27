--龍相剣現
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从卡组把1只「相剑」怪兽加入手卡。自己场上有同调怪兽存在的场合，也能作为代替把1只幻龙族怪兽加入手卡。
-- ②：这张卡被除外的场合，以自己场上1只「相剑」怪兽或者幻龙族怪兽为对象才能发动。那只怪兽的等级直到回合结束时上升或者下降1星。
function c56465981.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：从卡组把1只「相剑」怪兽加入手卡。自己场上有同调怪兽存在的场合，也能作为代替把1只幻龙族怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(56465981,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,56465981)
	e1:SetTarget(c56465981.target)
	e1:SetOperation(c56465981.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡被除外的场合，以自己场上1只「相剑」怪兽或者幻龙族怪兽为对象才能发动。那只怪兽的等级直到回合结束时上升或者下降1星。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(56465981,1))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_REMOVE)
	e2:SetCountLimit(1,56465982)
	e2:SetTarget(c56465981.lvtg)
	e2:SetOperation(c56465981.lvop)
	c:RegisterEffect(e2)
end
-- ①效果过滤函数：筛选可加入手卡的「相剑」怪兽；若传入check为true（自己场上有同调怪兽），也可筛选幻龙族怪兽
function c56465981.thfilter(c,check)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
		and ((check and c:IsRace(RACE_WYRM)) or c:IsSetCard(0x16b))
end
-- 同调怪兽检测过滤器：筛选表侧表示的同调怪兽
function c56465981.checkfilter(c)
	return c:IsType(TYPE_SYNCHRO) and c:IsFaceup()
end
-- ①效果目标检查函数：根据自己场上是否有表侧同调怪兽检查卡组中是否存在可检索怪兽，并设置加手卡操作信息
function c56465981.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 检查自己怪兽区是否存在表侧表示的同调怪兽
		local check=Duel.IsExistingMatchingCard(c56465981.checkfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查自己卡组中是否存在满足thfilter条件的「相剑」怪兽或（check成立时）幻龙族怪兽
		return Duel.IsExistingMatchingCard(c56465981.thfilter,tp,LOCATION_DECK,0,1,nil,check)
	end
	-- 设置当前连锁的操作信息：从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理函数：重新判定同调怪兽条件，从卡组选择1只满足条件的怪兽加入手卡并展示
function c56465981.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时重新检查自己怪兽区是否存在表侧表示的同调怪兽
	local check=Duel.IsExistingMatchingCard(c56465981.checkfilter,tp,LOCATION_MZONE,0,1,nil)
	-- 向自己弹出提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组中选择1只符合条件的「相剑」怪兽或幻龙族怪兽
	local g=Duel.SelectMatchingCard(tp,c56465981.thfilter,tp,LOCATION_DECK,0,1,1,nil,check)
	if g:GetCount()>0 then
		-- 将所选的怪兽以效果原因加入自己手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的怪兽向对方玩家展示确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果过滤函数：筛选自己场上表侧表示、具有等级（等级大于0）的「相剑」怪兽或幻龙族怪兽
function c56465981.lvfilter(c)
	return (c:IsSetCard(0x16b) or (c:IsType(TYPE_MONSTER) and c:IsRace(RACE_WYRM))) and c:IsFaceup() and c:GetLevel()>0
end
-- ②效果目标函数：取自己场上1只符合条件的怪兽为对象（注意chkc校验存在缺失控制者限定的缺陷）
function c56465981.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】卡文②明确限定「以自己场上1只「相剑」怪兽或者幻龙族怪兽为对象」，chk==0与SelectTarget也均限定单侧tp，但此行chkc校验漏掉了chkc:IsControler(tp)；发生对象转移效果时，引擎可能误判对方场上符合条件的怪兽为合法目标，应改为if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c56465981.lvfilter(chkc) end
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c56465981.lvfilter(chkc) end
	-- 发动前检查：确认自己怪兽区存在可成为对象的「相剑」怪兽或幻龙族怪兽
	if chk==0 then return Duel.IsExistingTarget(c56465981.lvfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己弹出提示：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 取自己怪兽区1只符合lvfilter条件的怪兽作为效果对象
	Duel.SelectTarget(tp,c56465981.lvfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果处理函数：让玩家选择等级上升或下降1星（等级1时仅可选上升），并给对象怪兽附加持续到回合结束时的等级变化效果
function c56465981.lvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local sel=0
		local lvl=1
		if tc:IsLevel(1) then
			-- 对象怪兽当前等级为1时，只能选择「等级上升」选项
			sel=Duel.SelectOption(tp,aux.Stringid(56465981,2))  --"等级上升"
		else
			-- 对象怪兽当前等级不为1时，让玩家在「等级上升」和「等级下降」之间选择
			sel=Duel.SelectOption(tp,aux.Stringid(56465981,2),aux.Stringid(56465981,3))  --"等级上升/等级下降"
		end
		if sel==1 then
			lvl=-1
		end
		-- 那只怪兽的等级直到回合结束时上升或者下降1星。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetValue(lvl)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
