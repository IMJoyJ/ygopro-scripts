--ナイトエンド・アドミニストレーター
-- 效果：
-- 「夜尽巫师」＋调整以外的怪兽1只以上
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡特殊召唤成功的场合或者自己场上有这张卡以外的魔法师族怪兽特殊召唤的场合，以对方墓地1张卡为对象才能发动。那张卡除外。
-- ②：怪兽区域的这张卡被战斗或者对方的效果破坏的场合，以自己墓地1只4星以下的魔法师族怪兽为对象才能发动。那只怪兽特殊召唤。
function c3779493.initial_effect(c)
	-- 声明同调素材列表包含「夜尽巫师」（卡号 36107810）
	aux.AddMaterialCodeList(c,36107810)
	-- 注册同调召唤手续：对应卡文「「夜尽巫师」＋调整以外的怪兽1只以上」
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsCode,36107810),aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤成功的场合或者自己场上有这张卡以外的魔法师族怪兽特殊召唤的场合，以对方墓地1张卡为对象才能发动。那张卡除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(3779493,0))  --"对方墓地卡除外"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetTarget(c3779493.target)
	e1:SetOperation(c3779493.operation)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c3779493.condition)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：怪兽区域的这张卡被战斗或者对方的效果破坏的场合，以自己墓地1只4星以下的魔法师族怪兽为对象才能发动。那只怪兽特殊召唤。（注意：子函数 spcon 中 rp~=tp 在原因玩家为 PLAYER_NONE 时也会误判为对方效果，应改为 rp==1-tp）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(3779493,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,3779493)
	e3:SetCondition(c3779493.spcon)
	e3:SetTarget(c3779493.sptg)
	e3:SetOperation(c3779493.spop)
	c:RegisterEffect(e3)
end
-- 过滤条件：表侧表示且控制者为 tp 的魔法师族怪兽
function c3779493.cfilter(c,tp)
	return c:IsRace(RACE_SPELLCASTER) and c:IsFaceup() and c:IsControler(tp)
end
-- 检查事件组 eg 中是否存在至少 1 只除这张卡自身外、自己场上表侧表示的魔法师族怪兽
function c3779493.condition(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c3779493.cfilter,1,e:GetHandler(),tp)
end
-- ①效果的目标处理函数：检查并选取对方墓地 1 张可除外的卡作为对象，设置除外操作信息
function c3779493.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and chkc:IsAbleToRemove() end
	-- 发动条件检查：对方墓地是否存在至少 1 张可成为对象并被除外的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil) end
	-- 向自己客户端发送选择提示：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让 tp 从对方墓地选择 1 张可除外的卡设为效果对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,1,nil)
	-- 登记操作信息：预计除外所选对象卡 g（1 张）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- ①效果的结算函数：取得对象卡，若仍与效果保持联系则将其除外
function c3779493.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取①效果在发动时选定的对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象卡以表侧表示因效果除外
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
-- ②效果的发动条件函数：判定先前位于怪兽区域的这张卡是否因战斗或对方效果被破坏（注：第 58 行 rp~=tp 存在 YGO104 缺陷）
function c3779493.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- [缺陷/YGO104] 判定对方效果破坏时误用 rp~=tp；ocgcore 中 PLAYER_NONE=2（如代破等 REASON_EFFECT|REASON_REPLACE 场景见 processor.cpp:3120），当 rp==PLAYER_NONE 时 rp~=tp 仍会成立导致误触发，应改为 rp==1-tp；另注意 REASON_BATTLE 分支未限定 IsPreviousControler(tp)
	return c:IsPreviousLocation(LOCATION_MZONE) and (rp~=tp and c:IsReason(REASON_EFFECT) and c:IsPreviousControler(tp) or c:IsReason(REASON_BATTLE))
end
-- 过滤条件：4 星以下、魔法师族且能以通常规则特殊召唤的怪兽
function c3779493.filter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsRace(RACE_SPELLCASTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的目标处理函数：检查自己怪兽区空位及墓地满足条件的魔法师族怪兽（chkc 分支用于连锁对象校验）
function c3779493.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c3779493.filter(chkc,e,tp) end
	-- 发动条件检查：自己场上是否存在可用的怪兽区域空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动条件检查：自己墓地是否存在满足条件的 4 星以下魔法师族怪兽可作为对象并特殊召唤
		and Duel.IsExistingTarget(c3779493.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己客户端发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让 tp 从自己墓地选择 1 只满足条件的怪兽设为效果对象
	local g=Duel.SelectTarget(tp,c3779493.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记操作信息：预计特殊召唤所选对象卡 g（1 只）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的结算函数：取得对象怪兽，若仍与效果保持联系则将其特殊召唤
function c3779493.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果在发动时选定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
