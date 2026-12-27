--執愛のウヴァループ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在手卡存在的场合，以自己的场上·墓地1只同调怪兽为对象才能发动。那只怪兽除外，这张卡特殊召唤。
-- ②：这张卡在墓地存在的场合，以自己的场上·墓地1只同调怪兽为对象才能发动。那只怪兽除外，这张卡加入手卡。
function c98806751.initial_effect(c)
	-- ①：这张卡在手卡存在的场合，以自己的场上·墓地1只同调怪兽为对象才能发动。那只怪兽除外，这张卡特殊召唤。（卡文共通前提：这个卡名的①②的效果1回合各能使用1次。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(98806751,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,98806751)
	e1:SetTarget(c98806751.sptg)
	e1:SetOperation(c98806751.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合，以自己的场上·墓地1只同调怪兽为对象才能发动。那只怪兽除外，这张卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(98806751,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,98806752)
	e2:SetTarget(c98806751.thtg)
	e2:SetOperation(c98806751.thop)
	c:RegisterEffect(e2)
end
-- 定义①效果的对象过滤函数，判断卡c是否为满足条件的自己同调怪兽
function c98806751.spfilter(c,tp)
	-- 要求c是同调怪兽、可被除外、其离场后自己仍有可用怪兽区（腾格子），且位于墓地或场上表侧表示
	return c:IsType(TYPE_SYNCHRO) and c:IsAbleToRemove() and Duel.GetMZoneCount(tp,c)>0 and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end
-- ①效果的目标判定函数：处理对象转移校验、发动合法性检查及取对象操作
function c98806751.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and chkc:IsControler(tp) and c98806751.spfilter(chkc,tp) end
	-- 检查自己场上·墓地是否存在至少1只满足spfilter条件、可成为效果对象的同调怪兽
	if chk==0 then return Duel.IsExistingTarget(c98806751.spfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil,tp)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向己方玩家发送选择提示信息：“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己场上·墓地选择1只满足spfilter条件的同调怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c98806751.spfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil,tp)
	-- 声明当前连锁将要执行1张卡片的除外操作（对象为所选同调怪兽）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
	-- 声明当前连锁将要执行本卡的特殊召唤操作
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果的处理函数：将对象怪兽除外后特殊召唤手卡的本卡
function c98806751.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的目标同调怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 检查目标怪兽仍与本效果关联，将其表侧除外成功且确实进入除外区，同时本卡仍与本效果关联
	if tc:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_REMOVED) and c:IsRelateToEffect(e) then
		-- 将本卡从手卡表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果的对象过滤函数，要求c是同调怪兽、可被除外，且位于墓地或场上表侧表示
function c98806751.thfilter(c)
	return c:IsType(TYPE_SYNCHRO) and c:IsAbleToRemove() and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup())
end
-- ②效果的目标判定函数：处理对象转移校验、发动合法性检查及取对象操作
function c98806751.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- [真实缺陷/YGO304] 对象转移校验 `if chkc then` 漏写了自身排除条件 `chkc~=c`；同函数第54/57行的 IsExistingTarget 与 SelectTarget 均排除了自身 c，但 chkc 分支未排除，若受到暗迁士等转移效果对象的影响，可能将对象非法转移到墓地里的本卡自身（导致除外自己再回手）。正确写法应增加 `chkc~=c`。
	if chkc then return chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and chkc:IsControler(tp) and c98806751.thfilter(chkc) end
	-- 检查自己场上·墓地是否存在至少1只除本卡自身外的、满足thfilter条件的同调怪兽作为对象
	if chk==0 then return Duel.IsExistingTarget(c98806751.thfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,c)
		and c:IsAbleToHand() end
	-- 向己方玩家发送选择提示信息：“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己场上·墓地选择1只除本卡自身外满足thfilter条件的同调怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c98806751.thfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,c)
	-- 声明当前连锁将要执行1张卡片的除外操作（对象为所选同调怪兽）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
	-- 声明当前连锁将要执行本卡加入手卡的操作
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,0)
end
-- ②效果的处理函数：将对象怪兽除外后把墓地的本卡加入手卡
function c98806751.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的目标同调怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 检查目标怪兽仍与本效果关联，将其表侧除外成功且确实进入除外区，同时本卡仍与本效果关联
	if tc:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_REMOVED) and c:IsRelateToEffect(e) then
		-- 将墓地的本卡加入持有者手卡
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
