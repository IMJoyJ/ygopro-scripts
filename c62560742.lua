--TG レシプロ・ドラゴン・フライ
-- 效果：
-- 调整＋调整以外的怪兽1只
-- ①：1回合1次，以自己场上1只其他的「科技属」同调怪兽为对象才能发动。那只怪兽送去墓地。那之后，若作为送去墓地的那只怪兽的同调召唤的素材用过的一组怪兽全部是同调怪兽并在自己墓地齐集，可以把那一组特殊召唤。
function c62560742.initial_effect(c)
	-- 设置同调召唤手续：调整＋调整以外的怪兽1只
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1,1)
	c:EnableReviveLimit()
	-- ①：1回合1次，以自己场上1只其他的「科技属」同调怪兽为对象才能发动。那只怪兽送去墓地。那之后，若作为送去墓地的那只怪兽的同调召唤的素材用过的一组怪兽全部是同调怪兽并在自己墓地齐集，可以把那一组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(62560742,0))  --"同调解除"
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c62560742.target)
	e1:SetOperation(c62560742.operation)
	c:RegisterEffect(e1)
end
-- 对象过滤函数：判定是否为表侧表示的「科技属」（0x27）同调怪兽
function c62560742.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x27) and c:IsType(TYPE_SYNCHRO)
end
-- 目标与对象检查函数：校验并选择自己场上1只其他的「科技属」同调怪兽作为对象（注意：if chkc then分支漏写了控制者与非自身限定，详见第23行诊断）
function c62560742.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷/YGO304】对象转移校验缺失限定：chkc分支仅检查了LOCATION_MZONE和c62560742.filter(chkc)，缺少chkc:IsControler(tp)和chkc~=e:GetHandler()；与同函数单侧且排除自身的Duel.IsExistingTarget矛盾。发生转移对象效果时，可能非法转移到对方场上的「科技属」同调怪兽或这张卡自身。正确写法应补齐chkc:IsControler(tp) and chkc~=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c62560742.filter(chkc) end
	-- 发动前检查自己场上是否存在除自身以外的1只表侧表示「科技属」同调怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(c62560742.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 提示玩家选择1只「科技属」同调怪兽
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(62560742,2))  --"请选择1只「科技属」同调怪兽"
	-- 让玩家从自己场上选择1只除自身以外的表侧表示「科技属」同调怪兽作为发动对象
	local g=Duel.SelectTarget(tp,c62560742.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置操作信息：预计将选中的对象怪兽送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
end
-- 同调素材过滤函数：判定卡是否在自己墓地、属于同调怪兽、因成为该目标怪兽的同调素材而被送去墓地，且可被特殊召唤
function c62560742.mgfilter(c,e,tp,sync)
	return c:IsControler(tp) and c:IsLocation(LOCATION_GRAVE) and c:IsType(TYPE_SYNCHRO)
		and bit.band(c:GetReason(),0x80008)==0x80008 and c:GetReasonCard()==sync
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果处理函数：将对象怪兽送去墓地，若其为正规同调召唤且全部素材均满足条件并在自己墓地齐集，可选择将那一组素材特殊召唤
function c62560742.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local mg=tc:GetMaterial()
	local ct=mg:GetCount()
	local sumtype=tc:GetSummonType()
	-- 将对象怪兽因效果送去墓地，并确认其送墓成功且此前是以同调召唤方式登场
	if Duel.SendtoGrave(tc,REASON_EFFECT)~=0 and sumtype==SUMMON_TYPE_SYNCHRO
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and ct>0 and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己怪兽区的空位是否足够同时特殊召唤全部同调素材
		and ct<=Duel.GetLocationCount(tp,LOCATION_MZONE)
		-- 检查全部同调素材是否都在自己墓地齐集且满足苏生条件（同时兼容王家长眠之谷效果）
		and mg:FilterCount(aux.NecroValleyFilter(c62560742.mgfilter),nil,e,tp,tc)==ct
		-- 询问自己是否要把那一组同调素材怪兽特殊召唤
		and Duel.SelectYesNo(tp,aux.Stringid(62560742,1)) then  --"是否要把素材特殊召唤？"
		-- 中断当前效果处理，使送墓与之后的特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 将那一组同调素材怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(mg,0,tp,tp,false,false,POS_FACEUP)
	end
end
