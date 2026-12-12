--白鴉の騎士ザルティス
-- 效果：
-- 幻想魔族调整＋调整以外的怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡特殊召唤的场合，以场上最多2张魔法·陷阱卡为对象才能发动。那些卡回到手卡。
-- ②：这张卡被送去墓地的场合，可以把以从哪里送去墓地来对应的以下效果发动。
-- ●场上：从卡组把1张「白鸦」陷阱卡在自己场上盖放。
-- ●额外卡组：从自己墓地把1张「白鸦」卡加入手卡。
local s,id,o=GetID()
-- 初始化卡牌效果：设置同调召唤手续（幻想魔族调整＋调整以外的怪兽1只以上）与苏生限制，注册①特召时将场上最多2张魔陷弹回手卡的效果，以及②从场上或额外卡组送去墓地时分别盖放陷阱或回收墓地卡的两个分支效果。
function s.initial_effect(c)
	-- 为这张卡添加同调召唤手续：需要1只幻想魔族调整怪兽，以及1只以上调整以外的怪兽作为同调素材。
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_ILLUSION),aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡特殊召唤的场合，以场上最多2张魔法·陷阱卡为对象才能发动。那些卡回到手卡。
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
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡被送去墓地的场合，可以把以从哪里送去墓地来对应的以下效果发动。●场上：从卡组把1张「白鸦」陷阱卡在自己场上盖放。●额外卡组：从自己墓地把1张「白鸦」卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"盖放效果"
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.setcon)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetDescription(aux.Stringid(id,2))  --"回收效果"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetCondition(s.thcon2)
	e3:SetTarget(s.thtg2)
	e3:SetOperation(s.thop2)
	c:RegisterEffect(e3)
end
-- 过滤①效果的目标卡：必须是魔法或陷阱卡且可以返回手卡。
function s.thfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- ①效果的取对象及发动检查函数：检查双方场上是否存在可返回手卡的魔法·陷阱卡，选择其中1到2张作为对象并登记操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc,exc)
	if chkc then return chkc:IsOnField() and s.thfilter(chkc) end
	-- 在确认是否可发动时，检查双方场上是否存在至少1张可成为对象的魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingTarget(s.thfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向自己发送选择提示，指示玩家选择要返回手卡的魔法·陷阱卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 从双方场上选择1到2张可返回手卡的魔法·陷阱卡作为此连锁的对象。
	local g=Duel.SelectTarget(tp,s.thfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,2,nil)
	-- 登记①效果的操作信息：将选中的1到2张对象卡返回手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,g:GetCount(),0,0)
end
-- ①效果的处理函数：获取所有仍与连锁关联且仍在场上的对象卡，并将它们返回手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前仍与连锁关联且依然存在于场上的所有对象卡。
	local g=Duel.GetTargetsRelateToChain():Filter(Card.IsOnField,nil)
	if g:GetCount()>0 then
		-- 以效果将筛选出的对象卡全部返回各自持有者的手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
-- ②效果「场上」分支的发动条件函数：检查这张卡送去墓地前的位置是否在场上。
function s.setcon(e)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 过滤要盖放的卡：必须是「白鸦」陷阱卡且可以盖放在场上。
function s.setfilter(c)
	return c:IsSetCard(0x1f1) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
-- ②效果「场上」分支的目标检查函数：检查己方卡组是否存在可以盖放的「白鸦」陷阱卡。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在确认是否可发动时，检查自己卡组中是否存在至少1张可以盖放的「白鸦」陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
-- ②效果「场上」分支的处理函数：从自己卡组选择1张「白鸦」陷阱卡盖放在自己场上。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示，指示玩家选择要盖放的「白鸦」陷阱卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让自己在己方卡组中选择1张可以盖放的「白鸦」陷阱卡。
	local g=Duel.SelectMatchingCard(tp,s.setfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 将选中的「白鸦」陷阱卡盖放到自己场上的魔法与陷阱区域。
		Duel.SSet(tp,g)
	end
end
-- ②效果「额外卡组」分支的发动条件函数：检查这张卡送去墓地前的位置是否在额外卡组。
function s.thcon2(e)
	return e:GetHandler():IsPreviousLocation(LOCATION_EXTRA)
end
-- 过滤②效果「额外卡组」分支回收的卡：必须是「白鸦」卡且可以加入手卡。
function s.thfilter2(c)
	return c:IsSetCard(0x1f1) and c:IsAbleToHand()
end
-- ②效果「额外卡组」分支的目标检查函数：检查己方墓地是否存在可回收的「白鸦」卡，并登记加入手卡的操作信息。
function s.thtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在确认是否可发动时，检查自己墓地中是否存在至少1张可以加入手卡的「白鸦」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter2,tp,LOCATION_GRAVE,0,1,nil) end
	-- 登记②效果「额外卡组」分支的操作信息：预计从自己墓地把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果「额外卡组」分支的处理函数：从自己墓地选择1张不受王家长眠之谷影响的「白鸦」卡加入手卡，并展示给对方确认。
function s.thop2(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示，指示玩家选择要从墓地加入手卡的「白鸦」卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己墓地中结合王家长眠之谷过滤选择1张可以加入手卡的「白鸦」卡。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter2),tp,LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果将选中的「白鸦」卡加入持有者的手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 把加入手卡的卡展示给对方玩家确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
