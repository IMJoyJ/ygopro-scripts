--アブダクション
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以对方场上1只表侧表示怪兽为对象才能发动。原本种族、原本属性和原本的等级·阶级·连接是和作为对象的怪兽相同的1只怪兽从卡组·额外卡组除外，得到作为对象的怪兽的控制权。把原本卡名和作为对象的怪兽相同的怪兽用这个效果除外的场合，这个效果得到控制权的怪兽的效果无效化。
local s,id,o=GetID()
-- 注册卡片c21846145（绑架事件）的发动效果e1：取对方场上1只表侧表示怪兽为对象，除外同条件怪兽并夺取控制权（若同名则无效其效果）；注：e1:SetCategory漏写CATEGORY_REMOVE，详见id 16
function s.initial_effect(c)
	-- ①：以对方场上1只表侧表示怪兽为对象才能发动。原本种族、原本属性和原本的等级·阶级·连接是和作为对象的怪兽相同的1只怪兽从卡组·额外卡组除外，得到作为对象的怪兽的控制权。把原本卡名和作为对象的怪兽相同的怪兽用这个效果除外的场合，这个效果得到控制权的怪兽的效果无效化。（注：e1:SetCategory漏写CATEGORY_REMOVE，详见id 16）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_CONTROL)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 定义对象怪兽过滤函数cfilter：筛选控制权可以改变、表侧表示，且自己卡组·额外卡组存在满足rmfilter的可除外怪兽的对象
function s.cfilter(c,tp)
	return c:IsControlerCanBeChanged() and c:IsFaceup()
		-- 检查自己卡组·额外卡组是否存在至少1只满足rmfilter的可除外怪兽
		and Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,c)
end
-- 定义除外怪兽过滤函数rmfilter：筛选怪兽类型、原本种族与原本属性有交集、连接数/原本阶级/原本等级与对象相同且可除外的怪兽
function s.rmfilter(c,ec)
	local eq=false
	if c:IsAllTypes(TYPE_LINK+TYPE_MONSTER) then
		eq=ec:IsAllTypes(TYPE_LINK+TYPE_MONSTER) and c:GetLink()==ec:GetLink()
	elseif c:IsAllTypes(TYPE_XYZ+TYPE_MONSTER) then
		eq=ec:IsAllTypes(TYPE_XYZ+TYPE_MONSTER) and c:GetOriginalRank()==ec:GetOriginalRank()
	else
		eq=c:GetOriginalLevel()==ec:GetOriginalLevel()
	end
	return eq and c:IsAbleToRemove() and c:IsType(TYPE_MONSTER)
		and c:GetOriginalRace()&ec:GetOriginalRace()~=0
		and c:GetOriginalAttribute()&ec:GetOriginalAttribute()~=0
end
-- 定义发动效果的对象校验与选取函数target：验证对象转移合法性，选择对方场上1只表侧怪兽作为对象并设置控制权转移与除外的操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.cfilter(chkc,tp) end
	-- 发动条件检查：确认对方怪兽区至少存在1只满足cfilter且可成为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(s.cfilter,tp,0,LOCATION_MZONE,1,nil,tp) end
	-- 向发动玩家发送选择提示信息「请选择要改变控制权的怪兽」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 让发动玩家从对方怪兽区选择1只满足cfilter的表侧怪兽作为对象
	local g=Duel.SelectTarget(tp,s.cfilter,tp,0,LOCATION_MZONE,1,1,nil,tp)
	-- 设置操作信息：预计变更所选1只对象怪兽的控制权
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
	-- 设置操作信息：预计从自己卡组·额外卡组除外1张卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
end
-- 定义发动效果的处理函数activate：若对象仍合法，则从卡组·额外卡组选1只符合条件的怪兽除外，成功后夺取对象控制权，若原本卡名相同则无效其效果
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsType(TYPE_MONSTER) then
		-- 向发动玩家发送选择提示信息「请选择要除外的卡」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 让发动玩家从自己卡组·额外卡组选择1只满足rmfilter的怪兽
		local g=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,tc)
		-- 【真实脚本缺陷 YGO402】检查已选出怪兽并将其以效果原因表侧除外；但e1:SetCategory(CATEGORY_CONTROL)漏写了CATEGORY_REMOVE（而target第40行已设置SetOperationInfo(0,CATEGORY_REMOVE,...)且除外是必处理步骤），会导致IsHasCategory(CATEGORY_REMOVE)等分类检测误判；应改为CATEGORY_CONTROL+CATEGORY_REMOVE
		if g:GetCount()>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)~=0 then
			local rc=g:GetFirst()
			-- 尝试夺取对象怪兽的控制权，且确认成功并判断其原本卡名是否与被除外的怪兽相同
			if Duel.GetControl(tc,tp)~=0 and tc:GetOriginalCode()==rc:GetOriginalCode() then
				-- 把原本卡名和作为对象的怪兽相同的怪兽用这个效果除外的场合，这个效果得到控制权的怪兽的效果无效化（赋予EFFECT_DISABLE，持续至离场/转里侧等标准重置）
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e1)
				-- 把原本卡名和作为对象的怪兽相同的怪兽用这个效果除外的场合，这个效果得到控制权的怪兽的效果无效化（赋予EFFECT_DISABLE_EFFECT，持续至标准重置）
				local e2=Effect.CreateEffect(c)
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetCode(EFFECT_DISABLE_EFFECT)
				e2:SetValue(RESET_TURN_SET)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e2)
			end
		end
	end
end
