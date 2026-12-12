--白鴉の騎士アイトワラス
-- 效果：
-- 幻想魔族调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡特殊召唤的场合，以自己以及对方场上的卡各1张为对象才能发动。那些卡回到手卡。
-- ②：这张卡被送去墓地的场合，可以把以从哪里送去墓地来对应的以下效果发动。
-- ●场上：以场上1张卡为对象才能发动。那张卡回到卡组。
-- ●额外卡组：从自己墓地把1只「白鸦」怪兽特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：设置同调召唤手续与苏生限制，注册①特召成功弹回双方场上各1张卡、②从场上送墓弹回场上1张卡入卡组以及从额外卡组送墓苏生墓地「白鸦」怪兽的效果
function s.initial_effect(c)
	-- 设置同调召唤手续：幻想魔族调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_ILLUSION),aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡特殊召唤的场合，以自己以及对方场上的卡各1张为对象才能发动。那些卡回到手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"回到手卡"
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡被送去墓地的场合，可以把以从哪里送去墓地来对应的以下效果发动。●场上：以场上1张卡为对象才能发动。那张卡回到卡组。●额外卡组：从自己墓地把1只「白鸦」怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回收效果"
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.tdcon)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetDescription(aux.Stringid(id,2))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(s.spcon)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- ①效果对象过滤函数：筛选场上能够返回手卡且可成为此效果对象的卡
function s.thfilter(c,e)
	return c:IsAbleToHand() and c:IsCanBeEffectTarget(e)
end
-- ①效果子组检查函数：确保所选卡中自己控制与对方控制的卡数量相等（即双方各1张）
function s.gcheck(g,tp)
	return g:FilterCount(Card.IsControler,nil,tp)==g:FilterCount(Card.IsControler,nil,1-tp)
end
-- ①效果目标函数：从双方场上各选取1张可回手卡的卡作为对象，并登记返回手卡的操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取双方场上所有可成为对象且能返回手卡的卡片组
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil,e)
	if chk==0 then return g:CheckSubGroup(s.gcheck,2,2,tp) end
	-- 提示玩家选择要返回手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	local sg=g:SelectSubGroup(tp,s.gcheck,false,2,2,tp)
	-- 将选中的双方场上各1张卡设为本次连锁的对象
	Duel.SetTargetCard(sg)
	-- 登记操作信息：宣告将选中的对象卡返回手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,sg,sg:GetCount(),0,0)
end
-- ①效果处理函数：筛选仍与本连锁关联且留在场上的对象卡，将其返回手卡
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取所有仍与当前连锁保持关联且仍在场上的对象卡
	local sg=Duel.GetTargetsRelateToChain():Filter(Card.IsOnField,nil)
	if sg:GetCount()>0 then
		-- 将仍在场上的对象卡因效果返回持有者手卡
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
	end
end
-- ②效果（场上分支）发动条件：检查这张卡送去墓地前是否位于场上
function s.tdcon(e)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- ②效果（场上分支）目标函数：以双方场上1张可回卡组的卡为对象，并登记返回卡组的操作信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsAbleToDeck() end
	-- 发动检查：确认双方场上存在至少1张可成为对象且能返回卡组的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 提示玩家选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家选择双方场上1张可返回卡组的卡作为对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 登记操作信息：宣告将选中的1张对象卡返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
-- ②效果（场上分支）处理函数：若对象卡仍与连锁关联且在场上，则将其洗回持有者卡组
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsOnField() then
		-- 将对象卡因效果返回持有者卡组并洗切
		Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- ②效果（额外卡组分支）发动条件：检查这张卡送去墓地前是否位于额外卡组
function s.spcon(e)
	return e:GetHandler():IsPreviousLocation(LOCATION_EXTRA)
end
-- ②效果（额外卡组分支）过滤函数：筛选墓地中可被特殊召唤的「白鸦」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1f1) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果（额外卡组分支）目标函数：检查自己怪兽区空位及墓地可特召的「白鸦」怪兽，并登记特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己主要怪兽区有空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 且自己墓地存在至少1只可特殊召唤的「白鸦」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记操作信息：宣告将从自己墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果（额外卡组分支）处理函数：若自己怪兽区有空位，从自己墓地选择1只「白鸦」怪兽表侧表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若效果处理时自己主要怪兽区已无空位，则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只不受「王家长眠之谷」影响且可特殊召唤的「白鸦」怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「白鸦」怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
