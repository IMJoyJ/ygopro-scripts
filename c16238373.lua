--大電脳兵廠
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己场上1只念动力族怪兽为对象，支付那个等级×200基本分才能发动。比那只怪兽等级高并持有相同属性的1只机械族怪兽从卡组加入手卡。
-- ②：把这个回合没有送去墓地的这张卡从墓地除外，以自己的除外状态的念动力族怪兽和机械族怪兽各1只为对象才能发动。那之内的1只回到卡组最下面，另1只加入手卡。
local s,id,o=GetID()
-- 注册大电脑兵厂的①（发动取对象自己场上念动力族并支付等级×200LP检索同属性更高星机械族）与②（墓地除外取对象除外区的念动力与机械各1只，1只回卡组底、另1只加手卡）两个效果
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：以自己场上1只念动力族怪兽为对象，支付那个等级×200基本分才能发动。比那只怪兽等级高并持有相同属性的1只机械族怪兽从卡组加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把这个回合没有送去墓地的这张卡从墓地除外，以自己的除外状态的念动力族怪兽和机械族怪兽各1只为对象才能发动。那之内的1只回到卡组最下面，另1只加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回收除外的卡"
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id+o)
	-- 限制②效果在送去墓地的当回合不能发动（除非是归还等特殊情形）
	e2:SetCondition(aux.exccon)
	-- 将墓地的这张卡自身表侧除外作为②效果的发动代价
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
end
-- ①效果的辅助代价函数：写入标签 100 以配合 s.target 确认在选对象后支付等级×200基本分
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100)
	if chk==0 then return true end
end
-- ①效果的对象过滤函数：筛选自己场上表侧念动力族怪兽，确认玩家可支付其等级×200基本分且卡组存在对应可检索机械族怪兽
function s.cfilter(c,tp)
	-- 检查卡片是否为表侧念动力族怪兽，且玩家可支付其等级×200点基本分
	return c:IsFaceup() and c:IsRace(RACE_PSYCHO) and Duel.CheckLPCost(tp,c:GetLevel()*200)
		-- 检查卡组是否存在比该怪兽等级高、同属性且可加入手卡的机械族怪兽
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,c:GetLevel(),c:GetAttribute())
end
-- ①效果的检索过滤函数：筛选机械族、与对象共有属性、等级高于对象且可加入手卡的怪兽
function s.thfilter(c,lv,att)
	return c:IsRace(RACE_MACHINE) and bit.band(c:GetAttribute(),att)~=0 and c:GetLevel()>lv and c:IsAbleToHand()
end
-- ①效果的目标函数：验证标签并选取自己场上1只合法念动力族怪兽为对象，当场支付其等级×200基本分，并设置检索操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.cfilter(chkc,tp) end
	if chk==0 then
		if e:GetLabel()~=100 then return false end
		e:SetLabel(0)
		-- 发动条件检查：自己场上是否存在满足 s.cfilter 条件的念动力族怪兽
		return Duel.IsExistingTarget(s.cfilter,tp,LOCATION_MZONE,0,1,nil,tp)
	end
	e:SetLabel(0)
	-- 向发动玩家发送提示信息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己场上选择1只满足 s.cfilter 条件的念动力族怪兽作为对象
	local g=Duel.SelectTarget(tp,s.cfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	local tc=g:GetFirst()
	-- 按所选对象怪兽的等级×200支付基本分作为发动代价
	Duel.PayLPCost(tp,tc:GetLevel()*200)
	-- 设置操作信息：预计从卡组将1张卡加入自己手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：若对象怪兽仍表侧相关，则按其当前等级与属性从卡组检索1只更高星同属性机械族怪兽加入手卡并展示
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取①效果选取的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 向发动玩家发送提示信息：请选择要加入手牌的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 按对象怪兽的当前等级与属性，从卡组选择1只满足条件的机械族怪兽
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,tc:GetLevel(),tc:GetAttribute())
		if g:GetCount()>0 then
			-- 将选中的机械族怪兽加入自己手卡
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 向对方玩家展示加入手卡的怪兽
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
-- ②效果的对象过滤函数：筛选自己除外区表侧、可取对象、念动力或机械族且可回卡组或加入手卡的怪兽（注：第70行存在参数错传缺陷）
function s.tdfilter(c,e,tp)
	return c:IsFaceup() and c:IsType(TYPE_MONSTER) and c:IsCanBeEffectTarget(e)
		-- 【真缺陷/LUA105+LUA106】c:IsAbleToHand(e,0,tp) 误传了3个参数（疑似复制 IsCanBeSpecialSummoned 模板残留）；据 ocgcore/libcard.cpp:2430-2442，Card.IsAbleToHand 最多只接受1个可选整型 player 参数，第1个参数 Effect 对象 e 会被 lua_tointeger 强转为 0（强制检测玩家0而非发动玩家 tp），其余参数 0、tp 被静默忽略。当 tp==1 且存在玩家专属手卡回收限制时会判定错位；应改为 c:IsAbleToHand()。
		and (c:IsAbleToDeck() or c:IsAbleToHand(e,0,tp))
		and c:IsRace(RACE_MACHINE+RACE_PSYCHO)
end
-- ②效果的子组校验函数：确保选出的2张卡中1张可回卡组、1张可加入手卡，且包含机械族与念动力族各1只
function s.fselect(g,e,tp)
	return g:IsExists(Card.IsAbleToDeck,1,nil) and g:IsExists(Card.IsAbleToHand,1,nil)
		and g:IsExists(Card.IsRace,1,nil,RACE_MACHINE) and g:IsExists(Card.IsRace,1,nil,RACE_PSYCHO)
end
-- ②效果的目标函数：收集除外区满足条件（受第70行缺陷影响）的怪兽，选择合法的2只组合设为对象并设置回卡组与加入手卡操作信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取自己除外区所有满足 s.tdfilter 条件的卡片组
	local dg=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_REMOVED,0,nil,e,tp)
	if chkc then return false end
	if chk==0 then return dg:CheckSubGroup(s.fselect,2,2,e,tp) end
	-- 向发动玩家发送提示信息：请选择要操作的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
	local g=dg:SelectSubGroup(tp,s.fselect,false,2,2,e,tp)
	-- 将选中的2只怪兽设为本次连锁的对象
	Duel.SetTargetCard(g)
	-- 设置操作信息：预计将对象中的1张返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
	-- 设置操作信息：预计将对象中的1张加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②处理阶段辅助过滤函数：筛选仍可返回卡组的怪兽
function s.thfilter2(c,e,tp)
	return c:IsAbleToDeck()
end
-- ②效果的处理函数：从仍相关的对象中选1只放到卡组最下面，确认其回到卡组/额外后将另1只加入手卡并展示
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中仍与本次效果相关的对象怪兽组
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if tg:GetCount()>0 then
		-- 向发动玩家发送提示信息：请选择要返回卡组的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		local sg=tg:FilterSelect(tp,s.thfilter2,1,1,nil,e,tp)
		if sg:GetCount()>0 then
			-- 向双方提示已选择返回卡组最下面的那张对象卡
			Duel.HintSelection(sg)
			-- 将选中的对象卡放到自己卡组最下面
			aux.PlaceCardsOnDeckBottom(tp,sg)
			tg:Sub(sg)
			if sg:GetFirst():IsLocation(LOCATION_DECK+LOCATION_EXTRA) and tg:GetCount()>0 and tg:GetFirst():IsAbleToHand() then
				-- 将另一张仍相关的对象卡加入自己手卡
				Duel.SendtoHand(tg,nil,REASON_EFFECT)
				-- 向对方玩家展示加入手卡的怪兽
				Duel.ConfirmCards(1-tp,tg)
			end
		end
	end
end
