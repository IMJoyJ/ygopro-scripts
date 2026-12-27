--蕾禍ノ玄神憑月
-- 效果：
-- 昆虫族·植物族·爬虫类族怪兽2只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从自己墓地把最多2只怪兽除外，以那个数量的对方场上的魔法·陷阱卡为对象才能发动。那些卡破坏。
-- ②：这张卡在墓地存在的场合，以自己场上1只昆虫族·植物族·爬虫类族怪兽为对象才能发动。那只怪兽回到卡组最下面，这张卡特殊召唤。这个回合，自己不是昆虫族·植物族·爬虫类族怪兽不能特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册连接召唤手续、苏生限制以及①②两个起动效果。
function s.initial_effect(c)
	-- 添加连接召唤手续：需要2只以上符合 s.lkfilter 条件的怪兽作为连接素材。
	aux.AddLinkProcedure(c,s.lkfilter,2,99)
	c:EnableReviveLimit()
	-- ①：从自己墓地把最多2只怪兽除外，以那个数量的对方场上的魔法·陷阱卡为对象才能发动。那些卡破坏。（这个卡名的①的效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"魔陷破坏"
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.descost)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合，以自己场上1只昆虫族·植物族·爬虫类族怪兽为对象才能发动。那只怪兽回到卡组最下面，这张卡特殊召唤。（这个卡名的②的效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"墓地特殊召唤"
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 连接素材过滤函数：检查素材怪兽的连接种族是否包含昆虫族、植物族或爬虫类族。
function s.lkfilter(c)
	return c:IsLinkRace(RACE_INSECT+RACE_PLANT+RACE_REPTILE)
end
-- ①效果代价过滤函数：检查卡片是否为怪兽且能作为代价被除外。
function s.costfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
-- ①效果的代价函数：仅设置未使用的 Label(100) 并返回 true，实际除外代价在 s.destg 中支付（属冗余赋值但不影响功能）。
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100)
	if chk==0 then return true end
end
-- ①效果的目标选择函数：检查条件后从自己墓地除外1~2只怪兽作为代价，再取相同数量的对方场上魔法·陷阱卡为破坏对象。【真实缺陷/YGO304】chkc 分支漏检 chkc:IsControler(1-tp)。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷/YGO304】对象转移校验 chkc 分支缺少 chkc:IsControler(1-tp)，与同函数第45/52行仅限对方场上的 IsExistingTarget/SelectTarget 矛盾；遇到转移对象效果时可能被非法转移至自己场上的魔法·陷阱卡，应补充 and chkc:IsControler(1-tp)。
	if chkc then return chkc:IsOnField() and chkc:IsType(TYPE_SPELL+TYPE_TRAP) end
	-- 发动前检查自己墓地至少有1只可作为代价除外的怪兽，且对方场上至少有1张可成为对象的魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,1,nil) and Duel.IsExistingTarget(Card.IsType,tp,0,LOCATION_ONFIELD,1,nil,TYPE_SPELL+TYPE_TRAP) end
	-- 统计对方场上可成为对象的魔法·陷阱卡数量，作为最多可除外怪兽数的上限依据。
	local rt=Duel.GetTargetCount(Card.IsType,tp,0,LOCATION_ONFIELD,nil,TYPE_SPELL+TYPE_TRAP)
	-- 向自己发送选择要除外的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	if rt>2 then rt=2 end
	-- 让玩家从自己墓地选择1至 rt 只（最多2只）符合条件的怪兽。
	local rg=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,1,rt,nil)
	-- 将选中的怪兽以表侧表示作为代价除外，并记录实际除外数量 cg。
	local cg=Duel.Remove(rg,POS_FACEUP,REASON_COST)
	-- 向自己发送选择要破坏的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 在对方场上精确选择 cg 张魔法·陷阱卡作为破坏对象。
	local g=Duel.SelectTarget(tp,Card.IsType,tp,0,LOCATION_ONFIELD,cg,cg,nil,TYPE_SPELL+TYPE_TRAP)
	-- 设置当前连锁的操作信息：声明将破坏所选对象 g 共 cg 张卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,cg,0,0)
end
-- ①效果的结算处理函数：获取连锁对象中仍与效果有联系的卡并将其破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中指定的对象卡片组。
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local rg=tg:Filter(Card.IsRelateToEffect,nil,e)
	if #rg>0 then
		-- 按效果破坏所有仍与本效果保持联系的对象魔法·陷阱卡。
		Duel.Destroy(rg,REASON_EFFECT)
	end
end
-- ②效果的对象过滤函数：检查怪兽是否表侧表示、属于昆虫/植物/爬虫类族、能返回卡组且离开后自己有可用怪兽区。
function s.tdfilter(c,tp)
	-- 依次判定卡片表侧表示、种族为昆虫/植物/爬虫类族、其离场后自己至少有1个可用主要怪兽区，以及能否返回卡组。
	return c:IsFaceup() and c:IsRace(RACE_INSECT+RACE_PLANT+RACE_REPTILE) and Duel.GetMZoneCount(tp,c)>0 and c:IsAbleToDeck()
end
-- ②效果的目标选择函数：检查对象转移与发动条件（自己场上有满足条件的怪兽且墓地自身可特殊召唤）。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.tdfilter(chkc,tp) end
	-- 发动前检查自己怪兽区是否存在满足 s.tdfilter 条件且可成为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.tdfilter,tp,LOCATION_MZONE,0,1,nil,tp)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) end
	-- 向自己发送选择要返回卡组的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 选择自己场上1只符合条件的昆虫族·植物族·爬虫类族怪兽作为对象。
	local g=Duel.SelectTarget(tp,s.tdfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 设置返回卡组的操作信息，指向所选对象怪兽。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,#g,0,0)
	-- 设置特殊召唤的操作信息，指向墓地里的这张卡自身。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ②效果的结算处理函数：若对象怪兽仍有效则将其送回卡组最下面，确认回到卡组/额外卡组且有空位后将自身从墓地特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 确认对象仍与本效果有联系且为怪兽后，将其按效果送回持有者卡组最下面（额外怪兽则返回额外卡组）并检查操作成功。
	if tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) and Duel.SendtoDeck(tc,nil,SEQ_DECKBOTTOM,REASON_EFFECT)~=0
		and tc:IsLocation(LOCATION_DECK+LOCATION_EXTRA)
		-- 确认自己主要怪兽区仍有空位且墓地里的这张卡自身仍与本效果有联系。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsRelateToEffect(e) then
		-- 将自身以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
	-- 这个回合，自己不是昆虫族·植物族·爬虫类族怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将本回合种族特殊召唤限制的誓约效果注册给控制者自己。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制条件函数：禁止特殊召唤种族不包含昆虫族、植物族或爬虫类族的怪兽。
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsRace(RACE_INSECT+RACE_PLANT+RACE_REPTILE)
end
