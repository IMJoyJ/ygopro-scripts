--ベアルクティ－メガビリス
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己·对方的主要阶段，从手卡把这张卡以外的1只7星以上的怪兽解放才能发动。这张卡从手卡特殊召唤。这个效果的发动后，直到回合结束时自己若非持有等级的怪兽则不能特殊召唤。
-- ②：自己场上有其他的「北极天熊」怪兽存在的状态，这张卡特殊召唤成功的场合，以对方墓地1张卡为对象才能发动。那张卡除外。
-- 初始化卡片效果入口函数。（注：静态分析YGO253报缺少7星等级判定属误报，7星以上的手卡解放条件已封装在utility.lua的aux.AddUrsarcticSpSummonEffect内部Auxiliary.UrsarcticReleaseFilter函数中：c:IsLevelAbove(7) and c:IsLocation(LOCATION_HAND)）
function c81108658.initial_effect(c)
	-- 调用通用函数注册①效果：双方主要阶段从手卡解放1只其他7星以上怪兽将自身特召，并附带回合结束前不能特召无等级怪兽的自肃（返回效果对象e1以继续设置描述与次数限制）
	local e1=aux.AddUrsarcticSpSummonEffect(c)
	e1:SetDescription(aux.Stringid(81108658,0))
	e1:SetCountLimit(1,81108658)
	-- ②：自己场上有其他的「北极天熊」怪兽存在的状态，这张卡特殊召唤成功的场合，以对方墓地1张卡为对象才能发动。那张卡除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(81108658,1))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,81108659)
	e2:SetCondition(c81108658.rmcon)
	e2:SetTarget(c81108658.rmtg)
	e2:SetOperation(c81108658.rmop)
	c:RegisterEffect(e2)
end
-- 筛选器：判断卡片c是否为表侧表示的「北极天熊」(0x163)怪兽
function c81108658.confilter(c)
	return c:IsFaceup() and c:IsSetCard(0x163)
end
-- 定义②效果的发动条件函数：自己怪兽区域需存在除此卡外的表侧表示「北极天熊」怪兽
function c81108658.rmcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域排除自身（e:GetHandler()）后，是否存在至少1只表侧表示的「北极天熊」怪兽
	return Duel.IsExistingMatchingCard(c81108658.confilter,tp,LOCATION_MZONE,0,1,e:GetHandler())
end
-- 定义②效果的对象校验与设定函数：确认对方墓地存在可被除外的卡，选择1张作为对象并登记除外操作信息
function c81108658.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and chkc:IsAbleToRemove() end
	-- 检查对方墓地是否存在至少1张可成为对象并被除外的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil) end
	-- 向自己发送选择提示：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从对方墓地选择1张可除外的卡作为②效果的对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,1,nil)
	-- 登记操作信息：预计将对象卡g（1张）除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- 定义②效果的处理函数：若对象卡仍与效果有关联，则将其表侧表示除外
function c81108658.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果发动时指定的对方墓地对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因将对象卡tc表侧表示除外
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
