--紅蓮の王者
-- 效果：
-- 调整＋调整以外的暗属性怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡同调召唤的场合才能发动。从卡组把有「红莲魔龙」的卡名记述的1张卡加入手卡。
-- ②：对方把怪兽的效果发动时，把场上的这张卡除外才能发动。从额外卡组把1只「红莲魔龙」当作同调召唤作特殊召唤。这个效果特殊召唤的怪兽的攻击力变成2倍，不会被对方的效果破坏。
local s,id,o=GetID()
-- 卡片初始化函数：注册「红莲魔龙」卡名记述、同调召唤手续、复苏限制以及①②两个效果
function s.initial_effect(c)
	-- 记录这张卡的文本上记述了「红莲魔龙」（70902743）的卡名
	aux.AddCodeList(c,70902743)
	-- 定义同调召唤手续：调整1只＋调整以外的暗属性怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsAttribute,ATTRIBUTE_DARK),1)
	c:EnableReviveLimit()
	-- ①：这张卡同调召唤的场合才能发动。从卡组把有「红莲魔龙」的卡名记述的1张卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：对方把怪兽的效果发动时，把场上的这张卡除外才能发动。从额外卡组把1只「红莲魔龙」当作同调召唤作特殊召唤。这个效果特殊召唤的怪兽的攻击力变成2倍，不会被对方的效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：自身必须是通过同调召唤方式特殊召唤成功的
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- ①效果的检索过滤函数：文本记述有「红莲魔龙」（70902743）的卡名且能加入手卡的卡
function s.thfilter(c)
	-- 检查卡片c是否记述了「红莲魔龙」（70902743）的卡名且可以加入手卡
	return aux.IsCodeListed(c,70902743) and c:IsAbleToHand()
end
-- ①效果的目标函数：chk==0时检查卡组是否存在满足thfilter条件的卡，并登记从卡组加入手卡的操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张满足thfilter条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记本次连锁的操作信息：从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：从卡组选1张记述有「红莲魔龙」卡名的卡加入手卡并给对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者发送选择提示：“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让控制者从自己卡组选择1张满足thfilter条件的卡
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果原因加入控制者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果的发动条件：发动效果的是对方（rp==1-tp）、发动卡为怪兽效果，且自身尚未被战斗破坏确定
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
		and re:IsActiveType(TYPE_MONSTER)
end
-- ②效果的发动代价：chk==0时检查自身能否作为代价除外，支付代价时将自身表侧除外
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
	-- 将场上的这张卡以表侧表示（POS_FACEUP）作为代价除外
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
-- ②效果的特殊召唤过滤函数：卡号为「红莲魔龙」（70902743）、能当作同调召唤特殊召唤，且存在可用的额外怪兽召唤格子
function s.spfilter(c,e,tp,sc)
	return c:IsCode(70902743) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false)
		-- 检查将sc（自身离场前占用格子）移开后，玩家tp是否有足够位置从额外卡组特殊召唤怪兽c
		and Duel.GetLocationCountFromEx(tp,tp,sc,c)>0
end
-- ②效果的目标函数：chk==0时检查是否存在强制同调素材限制，且额外卡组有符合spfilter条件的「红莲魔龙」
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家tp当前是否没有受到“必须作为同调素材”类效果的限制
	if chk==0 then return aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL)
		-- 检查自己额外卡组是否存在满足spfilter条件的「红莲魔龙」（传e:GetHandler()以计算自身离场后的空位）
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,e:GetHandler()) end
	-- 登记本次连锁的操作信息：从自己额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果的处理函数：重新检查素材限制后，从额外卡组选1只「红莲魔龙」当作同调召唤特殊召唤，赋予其攻击力变2倍与不被对方效果破坏的效果（注：缺少tc:SetMaterial(nil)，详见诊断行75）
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认没有受到“必须作为同调素材”类效果的限制，若有则中止处理
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL) then return end
	-- 向控制者发送选择提示：“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者从自己额外卡组选择1只满足spfilter条件的「红莲魔龙」
	local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil):GetFirst()
	-- [真实缺陷/YGO395] 使用SUMMON_TYPE_SYNCHRO执行Duel.SpecialSummonStep前缺少tc:SetMaterial(nil)。ocgcore的SpecialSummonStep不会自动清空目标卡的material_cards；若该「红莲魔龙」此前曾被正规同调召唤并回额外卡组，其GetMaterial()会残留旧素材。正确做法：在SpecialSummonStep前调用tc:SetMaterial(nil)。
	if tc and Duel.SpecialSummonStep(tc,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP) then
		-- 这个效果特殊召唤的怪兽的攻击力变成2倍，
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(tc:GetAttack()*2)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
		tc:RegisterEffect(e1)
		-- 不会被对方的效果破坏（并添加客户端提示描述）。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetDescription(aux.Stringid(id,2))  --"「红莲王者」的效果特殊召唤"
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
		e2:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		-- 设定该效果仅对对方的卡的效果破坏有效（aux.indoval）
		e2:SetValue(aux.indoval)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
		tc:RegisterEffect(e2)
		-- 结束SpecialSummonStep的分解召唤流程，使特殊召唤正式完成
		Duel.SpecialSummonComplete()
		tc:CompleteProcedure()
	end
end
