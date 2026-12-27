--タンホイザーゲート
-- 效果：
-- 选择自己场上2只攻击力1000以下的相同种族的怪兽才能发动。选择的2只怪兽变成那2只的等级合计的等级。
function c9831539.initial_effect(c)
	-- 选择自己场上2只攻击力1000以下的相同种族的怪兽才能发动。选择的2只怪兽变成那2只的等级合计的等级。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c9831539.target)
	e1:SetOperation(c9831539.activate)
	c:RegisterEffect(e1)
end
-- 定义第一只对象的过滤函数：表侧表示、等级1以上、攻击力1000以下，且自己场上另有同种族的符合条件怪兽可作为第二只对象。
function c9831539.filter1(c,tp)
	return c:IsLevelAbove(1) and c:IsAttackBelow(1000) and c:IsFaceup()
		-- 检查自己场上除 c 之外是否至少存在1只与 c 种族相同且满足 filter2 条件的怪兽作为对象。
		and Duel.IsExistingTarget(c9831539.filter2,tp,LOCATION_MZONE,0,1,c,c:GetRace())
end
-- 定义第二只对象的过滤函数：表侧表示、等级1以上、攻击力1000以下且属于指定种族 rac。
function c9831539.filter2(c,rac)
	return c:IsLevelAbove(1) and c:IsAttackBelow(1000) and c:IsFaceup() and c:IsRace(rac)
end
-- 定义取对象与发动检查函数：检查自己场上是否存在符合条件的2只怪兽，并依次选择2只相同种族的怪兽作为连锁对象。
function c9831539.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 / YGO304】对象转移校验缺少单侧控制者限定 chkc:IsControler(tp)（且缺少等级1以上、攻击力1000以下等筛选条件），与卡文“选择自己场上2只攻击力1000以下的相同种族的怪兽”及同函数单侧 Duel.IsExistingTarget/SelectTarget(tp,LOCATION_MZONE,0) 矛盾；若遇到转对象效果，校验可能错误允许将对象转移到对方怪兽或不满足条件的怪兽上（注：按OCG常规裁定，暗迁士等一般不能转移以2只以上为对象的卡）。应至少补充 chkc:IsControler(tp) 及基础属性校验。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 检查自己场上是否存在至少1对满足条件的相同种族、攻击力1000以下的表侧怪兽。
	if chk==0 then return Duel.IsExistingTarget(c9831539.filter1,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向玩家发出选择表侧表示怪兽作为第一只对象的提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己场上选择1只满足 filter1 条件的怪兽作为第一只连锁对象。
	local g1=Duel.SelectTarget(tp,c9831539.filter1,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 向玩家发出选择表侧表示怪兽作为第二只对象的提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己场上除第一只对象外选择1只同种族且满足 filter2 条件的怪兽作为第二只连锁对象。
	Duel.SelectTarget(tp,c9831539.filter2,tp,LOCATION_MZONE,0,1,1,g1:GetFirst(),g1:GetFirst():GetRace())
end
-- 定义魔法卡效果处理函数：获取2只对象怪兽，若双方仍表侧且与效果保持联系，则将两者等级都变为二者当前等级之和。
function c9831539.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的2只对象怪兽卡片组。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tc1=g:GetFirst()
	local tc2=g:GetNext()
	if tc1:IsRelateToEffect(e) and tc1:IsFaceup() and tc2:IsRelateToEffect(e) and tc2:IsFaceup() then
		local lv=tc1:GetLevel()+tc2:GetLevel()
		-- 选择的2只怪兽变成那2只的等级合计的等级。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(lv)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc1:RegisterEffect(e1)
		local e2=e1:Clone()
		tc2:RegisterEffect(e2)
	end
end
